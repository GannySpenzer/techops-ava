
variable "scope" {
  description = "Specifies whether this is for an AWS CloudFront distribution or for a regional application. Valid values are CLOUDFRONT or REGIONAL"
  type        = string
  default     = "REGIONAL"

  validation {
    condition     = contains(["CLOUDFRONT", "REGIONAL"], var.scope)
    error_message = "Scope must be either CLOUDFRONT or REGIONAL."
  }
}

variable "region" {
  description = "AWS region (required for REGIONAL scope, ignored for CLOUDFRONT)"
  type        = string
  default     = "us-east-1"
}

variable "default_action" {
  description = "The action to perform if none of the rules contained in the WebACL match. Valid values are ALLOW or BLOCK"
  type        = string
  default     = "ALLOW"

  validation {
    condition     = contains(["ALLOW", "BLOCK"], var.default_action)
    error_message = "Default action must be either ALLOW or BLOCK."
  }
}

variable "rules" {
  description = "List of WAF rules to apply to the web ACL"
  type        = any
  default     = []
}

variable "visibility_config" {
  description = "Configuration block that enables CloudWatch metrics and web request sampling"
  type = object({
    cloudwatch_metrics_enabled = bool
    metric_name                = string
    sampled_requests_enabled   = bool
  })
  default = {
    cloudwatch_metrics_enabled = true
    metric_name                = "waf-v2-webacl"
    sampled_requests_enabled   = true
  }
}

variable "association_resource_arns" {
  description = "List of ARNs of resources to associate with the WAF web ACL (e.g., ALB, API Gateway, CloudFront distribution)"
  type        = list(string)
  default     = []
}

variable "logging_configuration" {
  description = "Configuration for WAF logging to CloudWatch Logs"
  type = object({
    enabled                 = optional(bool, false)
    log_destination_configs = optional(list(string), [])
    retention_in_days       = optional(number, 30)
    redacted_fields = optional(list(object({
      single_header = optional(object({
        name = string
      }))
      single_query_argument = optional(object({
        name = string
      }))
      all_query_arguments = optional(object({}))
      uri_path            = optional(object({}))
      query_string        = optional(object({}))
      method              = optional(object({}))
    })), [])
  })
  default = {
    enabled = false
  }
}

