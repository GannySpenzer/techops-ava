variable "assume_role_policy_file" {
  type        = string
  description = "IAM trust policy"
  default     = ""
}

variable "assume_role_policy_string" {
  type        = string
  description = "IAM trust policy"
  default     = ""
}

variable "customer_managed_policies" {
  description = "List of customer-managed policies to create and attach"
  type = list(object({
    name        = string
    description = optional(string, "")
    path        = optional(string, "/")
    policy      = string # JSON policy document or abs path to json file
  }))
  default = []
}

variable "description" {
  type    = string
  default = ""
}

variable "managed_policy_arns" {
  type        = list(string)
  default     = []
  description = "List of existing managed policy ARNs to attach to the role"
}

variable "max_session_duration" {
  type        = number
  default     = 3600
  description = "The maximum session duration (in seconds) for the specified role. The value can range from 1 hour to 12 hours."
}

variable "path" {
  type    = string
  default = "/"
}

variable "role_name" {
  type        = string
  description = "Name of the IAM role"
}
