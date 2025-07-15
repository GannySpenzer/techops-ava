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

variable "cognito_user_pool_client" {
  type = object({
    name                                 = string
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
  })
  description = "Configuration for the Cognito User Pool Client"
}

variable "cognito_secret_name" {
  description = "Name of the Cognito secret in AWS Secrets Manager"
  type        = string
  default     = ""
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
  type = string
  default = "OPTIONAL"
}

variable "pool_name" {
  description = "name of the cognito user pool"
  type        = string
  default     = ""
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

variable "user_attributes" {
  description = "user attributes for cognito user pool"
  type        = list(string)
  default     = []
}
