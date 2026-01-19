locals {
  enabled   = coalesce(var.enabled, module.this.enabled, true)
  pool_name = coalesce(var.pool_name, module.this.name)
}

data "aws_region" "current" {}

module "cognito_label" {
  source  = "cloudposse/label/null"
  version = "0.25.0"

  enabled = local.enabled
  name    = local.pool_name
  stage   = module.this.stage
  context = module.this.context
}

module "cognito_lambdas" {
  source        = "./modules/cognito_lambdas"
  lambdas       = var.lambdas
  iam_roles     = var.iam_roles
  region        = data.aws_region.current.region
  user_pool_arn = aws_cognito_user_pool.this.arn

  label = module.cognito_label
}

resource "aws_cognito_user_pool" "this" {
  name = local.pool_name

  username_attributes      = var.user_attributes
  auto_verified_attributes = var.auto_verified_attributes
  mfa_configuration        = var.mfa_configuration

  admin_create_user_config {
    allow_admin_create_user_only = var.allow_admin_create_user_only
  }

  verification_message_template {
    default_email_option = "CONFIRM_WITH_CODE"
    email_message        = var.email_verification_message
    email_subject        = var.email_verification_subject
    sms_message          = var.sms_verification_message
  }

  email_configuration {
    email_sending_account  = var.email_configuration.email_sending_account
    from_email_address     = var.email_configuration.from_email_address
    reply_to_email_address = var.email_configuration.reply_to_email_address
    source_arn             = var.email_configuration.source_arn
  }

  dynamic "account_recovery_setting" {
    for_each = var.account_recovery_setting != null ? [var.account_recovery_setting] : []
    content {
      dynamic "recovery_mechanism" {
        for_each = account_recovery_setting.value.recovery_mechanisms
        content {
          name     = recovery_mechanism.value.name
          priority = recovery_mechanism.value.priority
        }
      }
    }
  }

  software_token_mfa_configuration {
    enabled = true
  }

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

  password_policy {
    minimum_length                   = var.password_policy.minimum_length
    require_uppercase                = var.password_policy.require_uppercase
    require_lowercase                = var.password_policy.require_lowercase
    require_numbers                  = var.password_policy.require_numbers
    require_symbols                  = var.password_policy.require_symbols
    temporary_password_validity_days = var.password_policy.temporary_password_validity_days
  }

  lambda_config {
    create_auth_challenge          = module.cognito_lambdas.lambda_arns["create-auth-challenge"]
    define_auth_challenge          = module.cognito_lambdas.lambda_arns["define-auth-challenge"]
    verify_auth_challenge_response = module.cognito_lambdas.lambda_arns["verify-auth-challenge"]
    pre_authentication             = module.cognito_lambdas.lambda_arns["pre-authentication"]
    pre_token_generation_config {
      lambda_version = "V3_0"
      lambda_arn     = module.cognito_lambdas.lambda_arns["pre-token-generation"]
    }
  }

  tags = module.cognito_label.tags
}

resource "aws_cognito_resource_server" "this" {
  for_each = { for rs in var.resource_servers : rs.identifier => rs }

  name         = each.value.name
  identifier   = each.value.identifier
  user_pool_id = aws_cognito_user_pool.this.id

  dynamic "scope" {
    for_each = each.value.scopes
    content {
      scope_name        = scope.value.scope_name
      scope_description = scope.value.scope_description
    }
  }
}

resource "aws_cognito_user_pool_client" "application_clients" {
  for_each = var.cognito_user_pool_clients

  name         = each.value.name
  user_pool_id = aws_cognito_user_pool.this.id

  generate_secret                      = each.value.generate_secret
  explicit_auth_flows                  = each.value.explicit_auth_flows
  allowed_oauth_flows                  = each.value.allowed_oauth_flows
  allowed_oauth_scopes                 = each.value.allowed_oauth_scopes
  allowed_oauth_flows_user_pool_client = each.value.allowed_oauth_flows_user_pool_client
  callback_urls                        = each.value.callback_urls
  logout_urls                          = each.value.logout_urls
  prevent_user_existence_errors        = try(each.value.prevent_user_existence_errors, "ENABLED")

  read_attributes  = var.read_attributes
  write_attributes = var.write_attributes

  access_token_validity  = try(each.value.access_token_validity, 1)
  id_token_validity      = try(each.value.id_token_validity, 1)
  refresh_token_validity = try(each.value.refresh_token_validity, 30)

  token_validity_units {
    access_token  = try(each.value.token_validity_units.access_token, "hours")
    id_token      = try(each.value.token_validity_units.id_token, "hours")
    refresh_token = try(each.value.token_validity_units.refresh_token, "days")
  }

  depends_on = [aws_cognito_resource_server.this]
}

resource "aws_cognito_user_group" "application_groups" {
  for_each = {
    for group in var.default_application_groups : group.name => group
  }

  name         = each.value.name
  user_pool_id = aws_cognito_user_pool.this.id
  description  = each.value.description
  precedence   = each.value.precedence

  depends_on = [aws_cognito_user_pool.this]
}

resource "aws_cognito_user_pool_domain" "this" {
  count = local.enabled && var.user_pool_domain != null && var.user_pool_domain.domain != null ? 1 : 0

  domain          = var.user_pool_domain.domain
  user_pool_id    = aws_cognito_user_pool.this.id
  certificate_arn = try(var.user_pool_domain.certificate_arn, null)
}

resource "null_resource" "delete_user_pool_domain" {
  count = local.enabled ? 1 : 0

  triggers = {
    user_pool_id = aws_cognito_user_pool.this.id
    pool_name    = local.pool_name
  }

  provisioner "local-exec" {
    when        = destroy
    command     = <<-EOT
      POOL_ID="${self.triggers.user_pool_id}"
      if [ -z "$POOL_ID" ] || [ "$POOL_ID" == "" ]; then
        echo "No user pool ID found, skipping domain deletion"
        exit 0
      fi
      DOMAIN=$(aws cognito-idp describe-user-pool --user-pool-id "$POOL_ID" --query 'UserPool.Domain' --output text 2>/dev/null || echo "")
      if [ -n "$DOMAIN" ] && [ "$DOMAIN" != "None" ] && [ "$DOMAIN" != "" ]; then
        echo "Deleting user pool domain: $DOMAIN for pool: $POOL_ID"
        aws cognito-idp delete-user-pool-domain --user-pool-id "$POOL_ID" --domain "$DOMAIN" || true
        # Wait a moment for the deletion to complete
        sleep 2
      else
        echo "No domain found for user pool: $POOL_ID"
      fi
    EOT
    interpreter = ["bash", "-c"]
  }
}

resource "null_resource" "secret_cleanup" {
  count = local.enabled ? 1 : 0

  triggers = {
    secret_id = aws_secretsmanager_secret.cognito_credentials.id
    region    = data.aws_region.current.id
  }

  provisioner "local-exec" {
    when        = destroy
    command     = <<-EOT
      SECRET_ID="${self.triggers.secret_id}"
      REGION="${self.triggers.region}"
      echo "Deleting secret $SECRET_ID immediately (recovery_window=0)..."
      aws secretsmanager delete-secret --secret-id "$SECRET_ID" --region "$REGION" --force-delete-without-recovery || true
      echo "Secret deleted immediately"
    EOT
    interpreter = ["bash", "-c"]
  }
  depends_on = [aws_secretsmanager_secret.cognito_credentials]
}

data "external" "secret_status" {
  count = local.enabled ? 1 : 0
  program = ["bash", "-c", <<-EOT
    SECRET_NAME="${module.this.stage}/cognito"
    
    # Check if secret exists
    if OUTPUT=$(aws secretsmanager describe-secret --secret-id "$SECRET_NAME" 2>&1); then
      DELETION_DATE=$(echo "$OUTPUT" | jq -r '.DeletedDate // empty' 2>/dev/null || echo "")
      SECRET_ARN=$(echo "$OUTPUT" | jq -r '.ARN // empty' 2>/dev/null || echo "")
      
      if [ -n "$DELETION_DATE" ] && [ "$DELETION_DATE" != "null" ] && [ "$DELETION_DATE" != "" ]; then
        echo "{\"exists\": \"true\", \"scheduled_for_deletion\": \"true\", \"arn\": \"$SECRET_ARN\"}"
      elif [ -n "$SECRET_ARN" ] && [ "$SECRET_ARN" != "null" ]; then
        echo "{\"exists\": \"true\", \"scheduled_for_deletion\": \"false\", \"arn\": \"$SECRET_ARN\"}"
      else
        echo "{\"exists\": \"false\", \"scheduled_for_deletion\": \"false\", \"arn\": \"\"}"
      fi
    else
      echo "{\"exists\": \"false\", \"scheduled_for_deletion\": \"false\", \"arn\": \"\"}"
    fi
  EOT
  ]
}

resource "null_resource" "restore_secret" {
  count = local.enabled && try(data.external.secret_status[0].result.scheduled_for_deletion, "false") == "true" ? 1 : 0

  triggers = {
    secret_name = "${module.this.stage}/cognito"
    secret_arn  = try(data.external.secret_status[0].result.arn, "")
  }

  provisioner "local-exec" {
    command     = "aws secretsmanager restore-secret --secret-id \"${self.triggers.secret_name}\" || true"
    interpreter = ["bash", "-c"]
    on_failure  = continue
  }
}

resource "aws_secretsmanager_secret" "cognito_credentials" {
  name        = "${module.this.stage}/cognito"
  description = "Cognito credentials for ${module.this.stage} environment"

  tags = module.cognito_label.tags

  depends_on = [null_resource.restore_secret]

  lifecycle {
    create_before_destroy = false
  }
}

resource "aws_secretsmanager_secret_version" "cognito_credentials" {
  secret_id = aws_secretsmanager_secret.cognito_credentials.id

  secret_string = jsonencode(merge(
    {
      AWS_COGNITO_USER_POOL_ID = aws_cognito_user_pool.this.id
      AWS_COGNITO_ISSUER       = "https://cognito-idp.${data.aws_region.current.region}.amazonaws.com/${aws_cognito_user_pool.this.id}"
    },
    merge([
      for key, client in aws_cognito_user_pool_client.application_clients : {
        (try(var.cognito_user_pool_clients[key].secret_key_id, null) != null ? var.cognito_user_pool_clients[key].secret_key_id : "${var.cognito_user_pool_clients[key].secret_key_prefix}_APP_CLIENT_ID")             = client.id
        (try(var.cognito_user_pool_clients[key].secret_key_secret, null) != null ? var.cognito_user_pool_clients[key].secret_key_secret : "${var.cognito_user_pool_clients[key].secret_key_prefix}_APP_CLIENT_SECRET") = client.client_secret
      }
    ]...)
  ))
  lifecycle {
    prevent_destroy = false
  }
  depends_on = [
    aws_cognito_user_pool.this,
    aws_cognito_user_pool_client.application_clients
  ]
}

resource "aws_apigatewayv2_api" "api" {
  name          = var.api_gateway.name
  protocol_type = var.api_gateway.protocol_type
  description   = try(var.api_gateway.description, null)

  tags = module.cognito_label.tags
}

resource "aws_apigatewayv2_authorizer" "jwt_auth" {
  name             = var.api_gateway_authorizer.name
  api_id           = aws_apigatewayv2_api.api.id
  authorizer_type  = var.api_gateway_authorizer.type
  identity_sources = var.api_gateway_authorizer.identity_sources
  jwt_configuration {
    audience = [for client in aws_cognito_user_pool_client.application_clients : client.id]
    issuer   = "https://${aws_cognito_user_pool.this.endpoint}"
  }
}

resource "aws_lambda_permission" "cognito_invoke" {
  for_each = local.enabled ? var.lambdas : {}

  statement_id  = "AllowCognitoInvoke"
  action        = "lambda:InvokeFunction"
  function_name = module.cognito_lambdas.mapped_lambdas[each.key].name
  principal     = "cognito-idp.amazonaws.com"

  source_arn = aws_cognito_user_pool.this.arn
  depends_on = [aws_cognito_user_pool.this]
}
