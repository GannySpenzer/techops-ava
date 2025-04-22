locals {
  enabled = coalesce(var.enabled, module.this.enabled, true)
  lambdas = coalesce(var.lambdas, module.this.lambdas, {})
} 

module "lambda_label" {
  source  = "cloudposse/label/null"
  version = "0.25.0"

  enabled = local.enabled
  context = module.this.context
}


resource "aws_lambda_function" "cognito_lambdas" {
  for_each = local.enabled ? var.lambdas : {}

  function_name = each.key
  role          = var.lambda_role_arn
  handler       = each.value.handler
  runtime       = each.value.runtime
  timeout       = each.value.timeout
  memory_size   = each.value.memory_size

  filename         = "${path.module}/builds/${each.key}.zip"
  source_code_hash = filebase64sha256("${path.module}/builds/${each.key}.zip")

  lifecycle {
    ignore_changes = [source_code_hash]
  }
  tags = {
    context = module.this.context
  }
}