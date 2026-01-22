# ECS Cluster for Debezium
resource "aws_ecs_cluster" "debezium" {
  name = "opx-eus1-ecs-debezium-dev"

  setting {
    name  = "containerInsights"
    value = "enabled"
  }

  tags = merge(
    var.tags,
    {
      Name = "opx-eus1-ecs-debezium-dev"
    }
  )
}

# ECS Task Definition for Debezium
resource "aws_ecs_task_definition" "debezium" {
  family                   = "opx-eus1-ecs-debezium-dev"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.debezium_cpu
  memory                   = var.debezium_memory
  execution_role_arn       = aws_iam_role.ecs_execution.arn
  task_role_arn            = aws_iam_role.debezium_task.arn

  container_definitions = jsonencode([
    {
      name      = "debezium"
      image     = var.debezium_image
      essential = true

      environment = [
        {
          name  = "KINESIS_STREAM_NAME"
          value = aws_kinesis_stream.main.name
        },
        {
          name  = "RDS_ENDPOINT"
          value = var.rds_endpoint
        },
        {
          name  = "RDS_DATABASE"
          value = var.rds_database_name
        },
        {
          name  = "SCRIPT_BUCKET"
          value = aws_s3_bucket.rds_scripts.id
        }
      ]

      secrets = [
        {
          name      = "RDS_USERNAME"
          valueFrom = "${aws_secretsmanager_secret.rds_credentials.arn}:username::"
        },
        {
          name      = "RDS_PASSWORD"
          valueFrom = "${aws_secretsmanager_secret.rds_credentials.arn}:password::"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.debezium.name
          "awslogs-region"        = data.aws_region.current.name
          "awslogs-stream-prefix" = "debezium"
        }
      }
    }
  ])

  tags = merge(
    var.tags,
    {
      Name = "opx-eus1-ecs-debezium-dev"
    }
  )
}

# ECS Service for Debezium
resource "aws_ecs_service" "debezium" {
  name            = "opx-eus1-ecs-debezium-service-dev"
  cluster         = aws_ecs_cluster.debezium.id
  task_definition = aws_ecs_task_definition.debezium.arn
  desired_count   = var.debezium_desired_count
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = aws_subnet.private[*].id
    security_groups  = [aws_security_group.debezium_ecs.id]
    assign_public_ip = false
  }

  # Ignore task definition changes - managed by application repo CI/CD
  lifecycle {
    ignore_changes = [task_definition, desired_count]
  }

  tags = merge(
    var.tags,
    {
      Name = "opx-eus1-ecs-debezium-service-dev"
    }
  )
}

# ECS Cluster for Search API
resource "aws_ecs_cluster" "search_api" {
  name = "opx-eus1-ecs-searchapi-dev"

  setting {
    name  = "containerInsights"
    value = "enabled"
  }

  tags = merge(
    var.tags,
    {
      Name = "opx-eus1-ecs-searchapi-dev"
    }
  )
}

# ECS Task Definition for Search API
resource "aws_ecs_task_definition" "search_api" {
  family                   = "opx-eus1-ecs-searchapi-dev"
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.search_api_cpu
  memory                   = var.search_api_memory
  execution_role_arn       = aws_iam_role.ecs_execution.arn
  task_role_arn            = aws_iam_role.search_api_task.arn

  container_definitions = jsonencode([
    {
      name      = "search-api"
      image     = var.search_api_image
      essential = true

      portMappings = [
        {
          containerPort = 8080
          protocol      = "tcp"
        }
      ]

      environment = [
        {
          name  = "OPENSEARCH_ENDPOINT"
          value = "https://${aws_opensearch_domain.main.endpoint}"
        },
        {
          name  = "DYNAMODB_TABLE"
          value = aws_dynamodb_table.staging.name
        }
      ]

      secrets = [
        {
          name      = "OPENSEARCH_USERNAME"
          valueFrom = "${aws_secretsmanager_secret.opensearch_master.arn}:username::"
        },
        {
          name      = "OPENSEARCH_PASSWORD"
          valueFrom = "${aws_secretsmanager_secret.opensearch_master.arn}:password::"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"
        options = {
          "awslogs-group"         = aws_cloudwatch_log_group.search_api.name
          "awslogs-region"        = data.aws_region.current.name
          "awslogs-stream-prefix" = "search-api"
        }
      }

      healthCheck = {
        command     = ["CMD-SHELL", "curl -f http://localhost:8080/health || exit 1"]
        interval    = 30
        timeout     = 5
        retries     = 3
        startPeriod = 60
      }
    }
  ])

  tags = merge(
    var.tags,
    {
      Name = "opx-eus1-ecs-searchapi-dev"
    }
  )
}

# ECS Service for Search API
resource "aws_ecs_service" "search_api" {
  name            = "opx-eus1-ecs-searchapi-service-dev"
  cluster         = aws_ecs_cluster.search_api.id
  task_definition = aws_ecs_task_definition.search_api.arn
  desired_count   = var.search_api_desired_count
  launch_type     = "FARGATE"

  network_configuration {
    subnets          = aws_subnet.private[*].id
    security_groups  = [aws_security_group.search_api_ecs.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.search_api.arn
    container_name   = "search-api"
    container_port   = 8080
  }

  # Ignore task definition changes - managed by application repo CI/CD
  lifecycle {
    ignore_changes = [task_definition, desired_count]
  }

  depends_on = [aws_lb_listener.https]

  tags = merge(
    var.tags,
    {
      Name = "opx-eus1-ecs-searchapi-service-dev"
    }
  )
}

# Data source for current region
data "aws_region" "current" {}
