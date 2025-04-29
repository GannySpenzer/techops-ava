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
    name              = string
    type              = string
    indentity_sources = list(string)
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
  description = "Cognito User Pool Client configuration"
  type = object({
    name                                  = string
    generate_secret                       = optional(bool, false)
    explicit_auth_flows                   = optional(list(string))
    allowed_oauth_flows                   = optional(list(string))
    allowed_oauth_scopes                  = optional(list(string))
    allowed_oauth_flows_user_pool_client  = optional(bool)
    callback_urls                         = optional(list(string))
    logout_urls                          = optional(list(string))
  })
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
    runtime     = optional(string, "nodejs18.x")
    handler     = optional(string, "index.handler")
    timeout     = optional(number, 10)
    memory_size = optional(number, 128)
  }))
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

