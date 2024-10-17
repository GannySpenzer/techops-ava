variable "efs" {
  type = object({
    enabled = bool
    name   = string
    encrypted = bool
    lifecycle_policy = optional(list(object({
      transition_to_ia                    = optional(string)
      transition_to_primary_storage_class = optional(string)
    })), [{}])
    performance_mode = optional(string, "generalPurpose")
    provisioned_throughput_in_mibps = optional(number)
    throughput_mode = optional(string, "bursting")
    sg_description = optional(string)
  })
  description = "values for efs"
}

variable delay_webhook_event  {
  type = number
  description = "Delay in seconds for the webhook event to be processed."
  default = 30
}

variable "github_app_id" {
  type = string
  description = "The app id for the Github runner app."
}

variable "github_app_secret_sm_name" {
  type = string
  description = "The secrets manager secret name for the Github runner app."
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

variable userdata_enabled {
  type        = bool
  description = "Toggle to enable userdata for the runner."
  default     = false
}

variable "instance_lifecycle_type" {
  type        = string
  description = "Lifecycle type for action runner instances. Options: spot or on-demand.."
}

variable "instance_types" {
  type        = set(string)
  description = "Set of instance types for the action runner."
  default     = ["m5ad.large", "m5d.large"]
}

variable "instance_ami_name" {
  type        = list(string)
  description = "Name of the Amazon Machine Image (AMI) for the GitHub Action runner."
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

variable "region" {
  type = string
  description = "The aws region"
  default = "us-east-1"
}

variable runner_additional_security_group_ids {
  type = list(string)
  description = "List of additional security groups IDs to apply to the runner."
  default = []
}

variable "runner_ephemeral_mode_enabled" {
  type        = bool
  description = "Toggle to activate ephemeral runners."
  default     = false
}

variable "runner_labels" {
  type        = list(string)
  description = "Additional labels for the GitHub Action runners."
  default     = ["default"]
}

variable "runner_maximum_count" {
  type        = number
  description = "Maximum number of EC2 action runners."
  default     = 10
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

variable "runner_role_arns" {
  type        = list(string)
  description = "IAM policy arns to attach to the runner"
  default = []
}

variable "vpc_id" {
  type        = string
  description = "ID of the Virtual Private Cloud (VPC) where the example resources will be deployed."
}

variable "vpc_subnet_ids" {
  type        = list(string)
  description = "List of subnet IDs within the VPC where the example resources will be deployed."
}
