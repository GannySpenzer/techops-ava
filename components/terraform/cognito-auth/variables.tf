variable "account_recovery_setting" {
  description = "Account recovery setting configuration"
  type = object({
    recovery_mechanisms = list(object({
      name     = string
      priority = number
    }))
  })
  default = null
}

variable "allow_admin_create_user_only" {
  description = "Admin create user configuration"
  type        = bool
  default     = false
}

variable "api_gateway" {
  description = "API Gateway configuration"
  type = object({
    name          = string
    protocol_type = string
    description   = optional(string)
  })
}

variable "api_gateway_authorizer" {
  description = "API Gateway authorizer configuration"
  type = object({
    name             = string
    type             = string
    identity_sources = list(string)
  })
}

variable "auto_verified_attributes" {
  description = "auto verified attributes for cognito user pool"
  type        = list(string)
  default     = []
}

variable "cognito_enabled" {
  description = "enables cognito user pool"
  type        = bool
  default     = true
}

variable "cognito_secret_name" {
  description = "Name of the Cognito secret in AWS Secrets Manager"
  type        = string
  default     = ""
}

variable "cognito_user_pool_clients" {
  type = map(object({
    name                                 = string
    application_group                    = optional(string) # The application group this client is associated with
    secret_key_prefix                    = optional(string) # Custom prefix for secret keys (e.g., "AWS_COGNITO_PORTAL" for "AWS_COGNITO_PORTAL_APP_CLIENT_ID" and "AWS_COGNITO_PORTAL_APP_CLIENT_SECRET"). Required if secret_key_id/secret_key_secret are not provided.
    secret_key_id                        = optional(string) # Custom full key name for client ID (overrides secret_key_prefix). Required if secret_key_prefix is not provided.
    secret_key_secret                    = optional(string) # Custom full key name for client secret (overrides secret_key_prefix). Required if secret_key_prefix is not provided.
    generate_secret                      = bool
    explicit_auth_flows                  = list(string)
    allowed_oauth_flows                  = list(string)
    allowed_oauth_scopes                 = list(string)
    allowed_oauth_flows_user_pool_client = bool
    callback_urls                        = list(string)
    logout_urls                          = list(string)
    prevent_user_existence_errors        = optional(string)
    access_token_validity                = optional(number)
    id_token_validity                    = optional(number)
    refresh_token_validity               = optional(number)
    token_validity_units = optional(object({
      access_token  = optional(string)
      id_token      = optional(string)
      refresh_token = optional(string)
    }))
  }))
  description = "Map of Cognito User Pool Clients, one per application. Each client has its own token policies to prevent token reuse across applications. At least one client must be provided."
  default     = {}

  validation {
    condition     = length(var.cognito_user_pool_clients) > 0
    error_message = "At least one app client must be configured in cognito_user_pool_clients."
  }

  validation {
    condition = alltrue([
      for key, client in var.cognito_user_pool_clients :
      (client.secret_key_prefix != null) ||
      (client.secret_key_id != null && client.secret_key_secret != null)
    ])
    error_message = "Each client must have either secret_key_prefix (for both ID and SECRET) or both secret_key_id and secret_key_secret specified. No defaults are provided."
  }
}

variable "email_configuration" {
  description = "Email configuration for the user pool"
  type = object({
    email_sending_account  = optional(string, "COGNITO_DEFAULT")
    from_email_address     = optional(string)
    reply_to_email_address = optional(string)
    source_arn             = optional(string)
  })
  default = {
    email_sending_account = "COGNITO_DEFAULT"
  }
}

variable "email_verification_message" {
  description = "Email verification message template"
  type        = string
  default     = null
}

variable "email_verification_subject" {
  description = "Email verification subject template"
  type        = string
  default     = null
}

variable "iam_roles" {
  description = "List of customer-managed policies to create and attach"
  type = map(object({
    role_name   = string
    description = optional(string, "")
    customer_managed_policies = map(object({
      name        = string
      description = optional(string, "")
      policy      = string
    }))
    max_session_duration = optional(number, 3600)
  }))
  default = {}
}

variable "lambdas" {
  description = "Map of Lambda function names to local source code paths"
  type = map(object({
    path        = string
    runtime     = optional(string, "nodejs22.x")
    handler     = optional(string, "index.handler")
    timeout     = optional(number, 10)
    memory_size = optional(number, 128)
  }))
}

variable "mfa_configuration" {
  description = "Sets mfa to optional or required"
  type        = string
  default     = "OPTIONAL"
}

variable "password_policy" {
  description = "Password policy for the Cognito User Pool"
  type = object({
    minimum_length                   = number
    require_uppercase                = optional(bool, false)
    require_lowercase                = optional(bool, false)
    require_numbers                  = optional(bool, false)
    require_symbols                  = optional(bool, false)
    temporary_password_validity_days = optional(number, 7)
  })
  default = {
    minimum_length = 8
  }

}

variable "pool_name" {
  description = "name of the cognito user pool"
  type        = string
  default     = ""
}

variable "read_attributes" {
  description = "read only attributes for cognito user pool"
  type        = list(string)
  default     = []
}

variable "region" {
  description = "AWS region"
  type        = string
}

variable "resource_servers" {
  description = "Cognito User Pool Resource Servers configuration"
  type = list(object({
    identifier = string
    name       = string
    scopes = list(object({
      scope_name        = string
      scope_description = string
    }))
  }))
  default = []
}

variable "schemas" {
  type = list(object({
    name                     = string
    attribute_data_type      = string
    developer_only_attribute = bool
    mutable                  = bool
    required                 = bool
    string_attribute_constraints = object({
      min_length = string
      max_length = string
    })
  }))
}

variable "sms_verification_message" {
  description = "SMS verification message template"
  type        = string
  default     = null
}

variable "user_attributes" {
  description = "user attributes for cognito user pool"
  type        = list(string)
  default     = []
}

variable "write_attributes" {
  description = "write only attributes for cognito user pool"
  type        = list(string)
  default     = []
}

variable "default_application_groups" {
  description = "List of default application groups to create in the Cognito User Pool. Each group represents an application/portal."
  type = list(object({
    name        = string
    description = optional(string, "")
    precedence  = optional(number, 0)
  }))
  default = [
    {
      name        = "urn:operix:app:portal"
      description = "Default portal application"
      precedence  = 0
    },
    {
      name        = "urn:operix:app:customer_portal"
      description = "Customer portal application"
      precedence  = 1
    },
    {
      name        = "urn:operix:app:provider_portal"
      description = "Provider portal application (not currently used)"
      precedence  = 2
    }
  ]
}

variable "user_pool_domain" {
  description = "Optional Cognito User Pool Domain configuration. If not provided, Terraform will attempt to discover and manage existing domains."
  type = object({
    domain          = optional(string)
    certificate_arn = optional(string)
  })
  default = null
}
