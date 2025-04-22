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

variable "api_gateway_authorizer" {
  type = object({
    name                     = string
    type      = string
    indentity_sources = list(string)
  })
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