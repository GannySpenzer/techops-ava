locals {
  ecs_execution_assume_role = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })

  kinesisanalytics_assume_role = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "kinesisanalytics.amazonaws.com"
        }
      }
    ]
  })
}

module "iam_ecs_execution" {
  source   = "../../../iam/modules/iam"
  for_each = lookup(var.iam_roles, "ecs-execution", null) != null ? { "ecs-execution" = var.iam_roles["ecs-execution"] } : {}

  role_name                 = each.value.role_name
  description               = each.value.description
  assume_role_policy_string = local.ecs_execution_assume_role
  customer_managed_policies = each.value.customer_managed_policies
  max_session_duration      = each.value.max_session_duration
  managed_policy_arns       = ["arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"]

  tags    = var.tags
  context = var.context
}

module "iam_debezium_task" {
  source   = "../../../iam/modules/iam"
  for_each = lookup(var.iam_roles, "debezium-task", null) != null ? { "debezium-task" = var.iam_roles["debezium-task"] } : {}

  role_name                 = each.value.role_name
  description               = each.value.description
  assume_role_policy_string = local.ecs_execution_assume_role
  customer_managed_policies = each.value.customer_managed_policies
  max_session_duration      = each.value.max_session_duration

  tags    = var.tags
  context = var.context
}

module "iam_ecs_api_task" {
  source   = "../../../iam/modules/iam"
  for_each = lookup(var.iam_roles, "ecs-api-task", null) != null ? { "ecs-api-task" = var.iam_roles["ecs-api-task"] } : {}

  role_name                 = each.value.role_name
  description               = each.value.description
  assume_role_policy_string = local.ecs_execution_assume_role
  customer_managed_policies = each.value.customer_managed_policies
  max_session_duration      = each.value.max_session_duration

  tags    = var.tags
  context = var.context
}

module "iam_flink" {
  source   = "../../../iam/modules/iam"
  for_each = lookup(var.iam_roles, "flink", null) != null ? { "flink" = var.iam_roles["flink"] } : {}

  role_name                 = each.value.role_name
  description               = each.value.description
  assume_role_policy_string = local.kinesisanalytics_assume_role
  customer_managed_policies = each.value.customer_managed_policies
  max_session_duration      = each.value.max_session_duration

  tags    = var.tags
  context = var.context
}

resource "aws_iam_service_linked_role" "opensearch" {
  count = 0

  aws_service_name = "opensearchservice.amazonaws.com"
  description      = "Service-linked role for OpenSearch to access VPC resources"
}
