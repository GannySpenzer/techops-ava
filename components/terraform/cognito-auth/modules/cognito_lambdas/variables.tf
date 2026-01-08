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

variable "user_pool_arn" {
  description = "ARN of the Cognito User Pool"
  type        = string
}

variable "label" {
  description = "Label for the Cognito Lambda module"
  type        = any
}

variable "region" {
  description = "AWS region"
  type        = any
}