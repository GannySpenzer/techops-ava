variable "efs_name" {
  description = "Name of the EFS file system"
  type        = string
  default     = "my-efs"
}

variable "efs_enabled" {
  description = "Whether to create the EFS file system"
  type        = bool
  default     = true
}

variable "encrypted" {
  description = "Whether the EFS file system should be encrypted"
  type        = bool
  default     = true
}

variable "lifecycle_policy" {
  description = "The lifecycle policy for EFS. Should be a list of maps, each containing `transition_to_ia` or `transition_to_primary_storage_class`."
  type        = list(object({
    transition_to_ia                    = optional(string)
    transition_to_primary_storage_class = optional(string)
  }))
  default = []
}

variable "performance_mode" {
  description = "The performance mode of the EFS file system"
  type        = string
  default     = "generalPurpose"
}

variable provisioned_throughput_in_mibps {
  description = "The throughput, measured in MiB/s, that you want to provision for the file system."
  type        = number
  default     = 0
}

variable "sg_description" {
  type        = string
  default     = "EFS security group"
  description = "The description of the security group for an EFS file system"
}

variable "throughput_mode" {
  description = "The throughtput mode of the EFS file system"
  type        = string
  default     = "bursting"
}

variable "vpc_id" {
  description = "VPC ID for the EFS mount targets"
  type        = string
}

variable "vpc_subnet_ids" {
  description = "List of subnet IDs for the EFS mount targets"
  type        = list(string)
}
