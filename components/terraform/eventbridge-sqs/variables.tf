variable "bus_name" {
  description = "Name of the EventBridge custom event bus"
  type        = string
  default     = null
}

variable "attach_sqs_policy" {
  description = "Whether to attach SQS policy to allow EventBridge to send messages"
  type        = bool
  default     = true
}

variable "sqs_target_arns" {
  description = "List of SQS ARNs that EventBridge can send messages to"
  type        = list(string)
  default     = []
}

variable "iam_role_name" {
  description = "Name of the IAM role for EventBridge (must be unique across regions)"
  type        = string
  default     = null
}

variable "iam_policy_name" {
  description = "Name of the IAM policy for EventBridge SQS access (must be unique across regions)"
  type        = string
  default     = null
}

variable "rules" {
  description = "Map of EventBridge rules"
  type = map(object({
    description         = optional(string)
    event_pattern       = optional(string)
    schedule_expression = optional(string)
    state               = optional(string, "ENABLED")
  }))
  default = {}
}

variable "targets" {
  description = "Map of EventBridge targets"
  type = map(list(object({
    name                         = string
    arn                          = string
    input                        = optional(string)
    input_path                   = optional(string)
    role_arn                     = optional(string)
    dead_letter_arn              = optional(string)
    message_group_id             = optional(string)
    input_transformer            = optional(object({
      input_paths    = optional(map(string), {})
      input_template = string
    }))
    retry_policy                 = optional(object({
      maximum_retry_attempts       = optional(number)
      maximum_event_age_in_seconds = optional(number)
    }))
  })))
  default = {}
}

variable "region" {
  description = "AWS region"
  type        = string
}
