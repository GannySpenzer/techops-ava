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
}

module "lambda_label" {
  source  = "cloudposse/label/null"
  version = "0.25.0"

  enabled = local.enabled
  context = module.this.context
}

module "artifact_packager" {
  source               = "cruxstack/artifact-packager/docker"
  version             = "1.3.7"
  for_each            = local.enabled ? var.lambdas : {}
  
  docker_build_context = "${path.module}/lambdas/${each.value.path}"
  docker_build_args = {
    force_remove = true
    no_cache     = true
  }
  docker_build_target  = "package"
  artifact_src_path    = "/tmp/package.zip"
}

module "iam" {
  source   = "../../../iam/modules/iam"
  for_each = var.iam_roles

  role_name                 = each.value.role_name
  description               = each.value.description
  assume_role_policy_string = local.assume_role_policy_string
  customer_managed_policies = each.value.customer_managed_policies
  max_session_duration      = each.value.max_session_duration
}

resource "aws_lambda_function" "cognito_lambdas" {
  for_each = local.enabled ? var.lambdas : {}

  function_name = each.key
  role          = module.iam.lambda-cognito-auth.role_arn
  handler       = each.value.handler
  runtime       = each.value.runtime
  timeout       = each.value.timeout
  memory_size   = each.value.memory_size

  filename         = module.artifact_packager[each.key].artifact_package_path
  source_code_hash = filebase64sha256(module.artifact_packager[each.key].artifact_package_path)

  lifecycle {
    create_before_destroy = true
    # ignore_changes = [
    #   source_code_hash,
    #   filename
    # ]
  }

  tags       = module.lambda_label.tags
  depends_on = [module.iam, module.artifact_packager]
}

resource "aws_lambda_permission" "cognito_invoke" {
  for_each = local.enabled ? var.lambdas : {}

  statement_id  = "AllowCognitoInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.cognito_lambdas[each.key].function_name
  principal     = "cognito-idp.amazonaws.com"
  
  source_arn = var.user_pool_arn
}

