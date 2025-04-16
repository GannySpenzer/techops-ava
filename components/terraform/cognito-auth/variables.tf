variable "cognito_name" {
  description = "Name of the EFS file system"
  type        = string
  default     = "my-efs"
}

variable "cognito_enabled" {
  description = "Whether to create the EFS file system"
  type        = bool
  default     = true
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