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

variable "lambda_role_arn" {
  description = "IAM Role ARN to attach to the Lambda functions"
  type        = string
}