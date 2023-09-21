variable "github_app_secrets" {
  type = object({
    id  = string
    key = string
  })
  description = "Object containing `id` and `key` for the GitHub app."
}

variable "github_organization" {
  type        = string
  description = "Name of the GitHub organization."
}

variable "github_organization_runner_enabled" {
  type        = bool
  description = "Toggle to activate runners for all projects in the organization."
  default     = true
}

variable "instance_lifecycle_type" {
  type        = string
  description = "Lifecycle type for action runner instances. Options: spot or on-demand.."
}

variable "key_pair_name" {
  description = "Key pair name"
  type        = string
  default     = null
}

variable "log_retention" {
  type        = number
  description = "Retention period (in days) for logs in CloudWatch."
  default     = 90
}

variable "runner_ephemeral_mode_enabled" {
  type        = bool
  description = "Toggle to activate ephemeral runners."
  default     = false
}

variable "runner_labels" {
  type        = list(string)
  description = "Additional labels for the GitHub Action runners."
  default     = ["tf-example-complete"]
}

variable "runner_maximum_count" {
  type        = number
  description = "Maximum number of EC2 action runners."
  default     = 10
}

variable "runner_version" {
  type        = string
  description = "Version of the GitHub Action runner."
}

variable "runner_min_running_time" {
  type        = number
  description = "Minimum runtime (in minutes) for an EC2 action runner before termination if idle."
  default     = 15
}

variable "runner_pool_config" {
  type = list(object({
    cron  = string
    tz    = optional(string, "America/New_York")
    count = number
  }))
  description = "List of time periods (cron expressions) to maintain a pool of warm runners."
  default     = []
}

variable "instance_types" {
  type        = set(string)
  description = "Set of instance types for the action runner."
  default     = ["m5ad.large", "m5d.large"]
}

variable "vpc_id" {
  type        = string
  description = "ID of the Virtual Private Cloud (VPC) where the example resources will be deployed."
}

variable "vpc_subnet_ids" {
  type        = list(string)
  description = "List of subnet IDs within the VPC where the example resources will be deployed."
}