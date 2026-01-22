# Security Group for OpenSearch
resource "aws_security_group" "opensearch" {
  name        = "sg-${var.name}-opensearch-${module.this.stage}"
  description = "Security group for OpenSearch domain"
  vpc_id      = var.vpc_id

  ingress {
    description     = "HTTPS from Search API ECS"
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = [aws_security_group.search_api_ecs.id]
  }

  ingress {
    description     = "HTTPS from Flink"
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = [aws_security_group.flink.id]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-opensearch-sg"
    }
  )
}

# Security Group for Debezium ECS
resource "aws_security_group" "debezium_ecs" {
  name        = "sg-${var.name}-debezium-ecs-${module.this.stage}"
  description = "Security group for Debezium ECS tasks"
  vpc_id      = var.vpc_id

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-debezium-ecs-sg"
    }
  )
}

# Security Group for Search API ECS
resource "aws_security_group" "search_api_ecs" {
  name        = "sg-${var.name}-search-api-ecs-${module.this.stage}"
  description = "Security group for Search API ECS tasks"
  vpc_id      = var.vpc_id

  ingress {
    description     = "HTTP from ALB"
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-search-api-ecs-sg"
    }
  )
}

# Security Group for ALB
resource "aws_security_group" "alb" {
  name        = "sg-${var.name}-alb-${module.this.stage}"
  description = "Security group for internal ALB"
  vpc_id      = var.vpc_id

  ingress {
    description = "HTTPS from VPC"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.main.cidr_block]
  }

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-alb-sg"
    }
  )
}

# Security Group for Flink
resource "aws_security_group" "flink" {
  name        = "sg-${var.name}-flink-${module.this.stage}"
  description = "Security group for Flink application"
  vpc_id      = var.vpc_id

  egress {
    description = "Allow all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    var.tags,
    {
      Name = "${var.name}-flink-sg"
    }
  )
}

# Allow Debezium ECS to connect to RDS
resource "aws_security_group_rule" "rds_from_debezium" {
  type                     = "ingress"
  from_port                = 3306
  to_port                  = 3306
  protocol                 = "tcp"
  security_group_id        = var.rds_security_group_id
  source_security_group_id = aws_security_group.debezium_ecs.id
  description              = "MySQL from Debezium ECS"
}
