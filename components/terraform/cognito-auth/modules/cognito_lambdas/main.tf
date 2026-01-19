locals {
  enabled = coalesce(var.enabled, module.this.enabled, true)

  assume_role_policy_string = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Principal = {
          Service = "lambda.amazonaws.com"
        },
        Action = "sts:AssumeRole"
      }
    ]
  })
  env_name_map = {
    "prod"  = "production"
    "stage" = "staging"
    "dev"   = "development"
  }
}
module "cognito_lambda_label" {
  source  = "cloudposse/label/null"
  version = "0.25.0"

  enabled = local.enabled
  context = var.label
}

resource "random_string" "lambda" {
  for_each = local.enabled ? var.lambdas : {}

  length  = 8
  special = false
  lower   = true
  upper   = false
  numeric = true
}

resource "random_string" "iam" {
  for_each = var.iam_roles

  length  = 8
  special = false
  lower   = true
  upper   = false
  numeric = true
}

module "artifact_packager" {
  source   = "cruxstack/artifact-packager/docker"
  version  = "1.4.0"
  for_each = local.enabled ? var.lambdas : {}

  docker_build_context = "${path.module}/lambdas/${each.value.path}"
  name                 = each.key
  docker_build_target  = "package"
  artifact_src_path    = "/tmp/package.zip"
  docker_build_args = {
    force_remove = true
    no_cache     = true
  }
}

# IAM roles with simple random string suffix
module "iam" {
  source   = "../../../iam/modules/iam"
  for_each = var.iam_roles

  # Simple format: role_name-randomstring
  role_name                 = "${each.value.role_name}-${random_string.iam[each.key].result}"
  description               = each.value.description
  assume_role_policy_string = local.assume_role_policy_string
  customer_managed_policies = each.value.customer_managed_policies
  max_session_duration      = each.value.max_session_duration

  tags = module.cognito_lambda_label.tags
}

resource "aws_lambda_function" "cognito_lambdas" {
  for_each = local.enabled ? var.lambdas : {}

  # Simple format: function_name-randomstring
  function_name = "${each.key}-${random_string.lambda[each.key].result}"
  role          = module.iam["lambda-cognito-auth"].role_arn
  handler       = each.value.handler
  runtime       = each.value.runtime
  timeout       = each.value.timeout
  memory_size   = each.value.memory_size

  filename         = module.artifact_packager[each.key].artifact_package_path
  source_code_hash = filebase64sha256(module.artifact_packager[each.key].artifact_package_path)

  lifecycle {
    create_before_destroy = true
  }
  environment {
    variables = {
      ENVIRONMENT = lookup(local.env_name_map, module.cognito_lambda_label.stage, module.cognito_lambda_label.stage)
    }
  }
  tags       = module.cognito_lambda_label.tags
  depends_on = [module.iam, module.artifact_packager]
}


