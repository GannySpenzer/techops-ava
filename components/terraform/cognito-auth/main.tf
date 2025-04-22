locals {
  enabled   = coalesce(var.enabled, module.this.enabled, true)
  pool_name = coalesce(var.pool_name, module.this.name)
}

module "cognito_label" {
  source  = "cloudposse/label/null"
  version = "0.25.0"

  enabled = local.enabled
  name    = local.pool_name
  context = module.this.context
}

module "cognito_lambdas" {
  source = "../modules/cognito_lambdas"

  lambda_role_arn = aws_iam_role.cognito_lambda_role.arn

  lambdas = var.lambdas
  enabled = local.enabled
}

resource "aws_cognito_user_pool" "this" {
  name = local.pool_name

  username_attributes      = var.user_attributes
  auto_verified_attributes = var.auto_verified_attributes

  dynamic "schema" {
    for_each = var.schemas
    content {
      name                     = schema.value.name
      attribute_data_type      = schema.value.attribute_data_type
      developer_only_attribute = schema.value.developer_only_attribute
      mutable                  = schema.value.mutable
      required                 = schema.value.required

      string_attribute_constraints {
        min_length = schema.value.string_attribute_constraints.min_length
        max_length = schema.value.string_attribute_constraints.max_length
      }
    }
  }

  lambda_config {
    create_auth_challenge          = aws_lambda_function.create_auth_challenge.arn
    define_auth_challenge          = aws_lambda_function.define_auth_challenge.arn
    verify_auth_challenge_response = aws_lambda_function.verify_auth_challenge_response.arn
    pre_sign_up                    = aws_lambda_function.pre_sign_up.arn
    pre_token_generation           = aws_lambda_function.pre_token_generation.arn
    pre_authentication             = aws_lambda_function.pre_auth.arn
  }
}

resource "aws_apigatewayv2_authorizer" "jwt_auth" {
  name             = var.api_gateway_authorizer.name
  api_id           = aws_apigatewayv2_api.api.id
  authorizer_type  = var.api_gateway_authorizer.type
  identity_sources = var.api_gateway_authorizer.indentity_sources
  jwt_configuration {
    audience = [aws_cognito_user_pool_client.backend_client.id]
    issuer   = "https://${aws_cognito_user_pool.backend_users.endpoint}"
  }
}

