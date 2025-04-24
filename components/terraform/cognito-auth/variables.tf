variable "pool_name" {
  description = "name of the cognito user pool"
  type        = string
  default     = ""
}

variable "cognito_enabled" {
  description = "enables cognito user pool"
  type        = bool
  default     = true
}

variable "user_attributes" {
  description = "user attributes for cognito user pool"
  type        = list(string)
  default     = []
}

variable "auto_verified_attributes" {
  description = "auto verified attributes for cognito user pool"
  type        = list(string)
  default     = []
}

# variable "api_gateway_authorizer" {
#   type = object({
#     name              = string
#     type              = string
#     indentity_sources = list(string)
#   })
# }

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
