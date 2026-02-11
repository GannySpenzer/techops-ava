resource "aws_ecs_cluster" "debezium" {
  name = var.ecs_cluster_debezium_name

  setting {
    name  = "containerInsights"
    value = var.ecs_container_insights_enabled ? "enabled" : "disabled"
  }

  tags = merge(
    var.tags,
    {
      Name = var.ecs_cluster_debezium_name
    }
  )
}

resource "aws_ecs_cluster" "search_api" {
  name = var.ecs_cluster_search_api_name

  setting {
    name  = "containerInsights"
    value = var.ecs_container_insights_enabled ? "enabled" : "disabled"
  }

  tags = merge(
    var.tags,
    {
      Name = var.ecs_cluster_search_api_name
    }
  )
}

data "aws_region" "current" {}

resource "aws_ecs_task_definition" "debezium" {
  family                   = var.ecs_task_definition_debezium_name
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.debezium_cpu
  memory                   = var.debezium_memory
  execution_role_arn       = module.iam_ecs_execution["ecs-execution"].role_arn
  task_role_arn            = module.iam_debezium_task["debezium-task"].role_arn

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
      Name = var.ecs_task_definition_debezium_name
    }
  )
}

resource "aws_ecs_service" "debezium" {
  name             = var.ecs_service_debezium_name
  cluster          = aws_ecs_cluster.debezium.id
  task_definition  = aws_ecs_task_definition.debezium.arn
  desired_count    = var.debezium_desired_count
  launch_type      = "FARGATE"
  platform_version = "1.4.0"

  network_configuration {
    subnets          = aws_subnet.private[*].id
    security_groups  = [aws_security_group.debezium_ecs.id]
    assign_public_ip = false
  }

  lifecycle {
    ignore_changes = [task_definition, desired_count]
  }

  tags = merge(
    var.tags,
    {
      Name = var.ecs_service_debezium_name
    }
  )
}

resource "aws_ecs_task_definition" "search_api" {
  family                   = var.ecs_task_definition_search_api_name
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.search_api_cpu
  memory                   = var.search_api_memory
  execution_role_arn       = module.iam_ecs_execution["ecs-execution"].role_arn
  task_role_arn            = module.iam_ecs_api_task["ecs-api-task"].role_arn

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
    }
  ])

  tags = merge(
    var.tags,
    {
      Name = var.ecs_task_definition_search_api_name
    }
  )
}

resource "aws_ecs_service" "search_api" {
  name             = var.ecs_service_search_api_name
  cluster          = aws_ecs_cluster.search_api.id
  task_definition  = aws_ecs_task_definition.search_api.arn
  desired_count    = var.search_api_desired_count
  launch_type      = "FARGATE"
  platform_version = "1.4.0"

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

  lifecycle {
    ignore_changes = [task_definition, desired_count]
  }

  tags = merge(
    var.tags,
    {
      Name = var.ecs_service_search_api_name
    }
  )
}

resource "aws_ecs_task_definition" "background_job" {
  family                   = var.ecs_task_definition_background_job_name
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.background_job_cpu
  memory                   = var.background_job_memory
  execution_role_arn       = module.iam_ecs_execution["ecs-execution"].role_arn
  task_role_arn            = module.iam_ecs_api_task["ecs-api-task"].role_arn

  container_definitions = jsonencode([
    {
      name      = "background-job"
      image     = var.background_job_image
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
        },
        {
          name  = "SQS_QUEUE_URL"
          value = aws_sqs_queue.export_jobs.url
        },
        {
          name  = "S3_EXPORT_BUCKET"
          value = aws_s3_bucket.records_export.id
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
          "awslogs-group"         = aws_cloudwatch_log_group.background_job.name
          "awslogs-region"        = data.aws_region.current.name
          "awslogs-stream-prefix" = "background-job"
        }
      }
    }
  ])

  tags = merge(
    var.tags,
    {
      Name = var.ecs_task_definition_background_job_name
    }
  )
}

resource "aws_ecs_service" "background_job" {
  name             = var.ecs_service_background_job_name
  cluster          = aws_ecs_cluster.search_api.id
  task_definition  = aws_ecs_task_definition.background_job.arn
  desired_count    = var.background_job_desired_count
  launch_type      = "FARGATE"
  platform_version = "1.4.0"

  network_configuration {
    subnets          = aws_subnet.private[*].id
    security_groups  = [aws_security_group.search_api_ecs.id]
    assign_public_ip = false
  }

  load_balancer {
    target_group_arn = aws_lb_target_group.background_job.arn
    container_name   = "background-job"
    container_port   = 8080
  }

  lifecycle {
    ignore_changes = [task_definition, desired_count]
  }

  tags = merge(
    var.tags,
    {
      Name = var.ecs_service_background_job_name
    }
  )
}
