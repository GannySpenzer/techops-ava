
variable "engine" {
  description = "The name of the cache engine to be used. Use 'valkey' for Valkey 8 or 'redis' for Redis 6+"
  type        = string
  default     = "valkey"
}

variable "engine_version" {
  description = "Version number of the cache engine to be used. For Valkey, use '8' or '8.0'. For Redis, use '6.x' or '7.x'"
  type        = string
  default     = "8"
}

variable "node_type" {
  description = "The instance class used"
  type        = string
  default     = "cache.t3.micro"
}

variable "num_cache_clusters" {
  description = "Number of cache clusters (nodes) in the replication group"
  type        = number
  default     = 1
}

variable "automatic_failover_enabled" {
  description = "Specifies whether a read-only replica will be automatically promoted to read/write primary if the existing primary fails"
  type        = bool
  default     = false
}

variable "multi_az_enabled" {
  description = "Specifies whether to enable Multi-AZ Support for the replication group"
  type        = bool
  default     = false
}

variable "port" {
  description = "The port number on which each of the cache nodes will accept connections"
  type        = number
  default     = 6379
}

variable "parameter_group_name" {
  description = "Name of the parameter group to associate with this replication group"
  type        = string
  default     = null
}

variable "subnet_group_name" {
  description = "Name of the cache subnet group to be used for the replication group"
  type        = string
}

variable "security_group_ids" {
  description = "List of security group IDs to associate with the replication group"
  type        = list(string)
  default     = []
}

variable "at_rest_encryption_enabled" {
  description = "Whether to enable encryption at rest"
  type        = bool
  default     = true
}

variable "transit_encryption_enabled" {
  description = "Whether to enable encryption in transit"
  type        = bool
  default     = false
}

variable "kms_key_id" {
  description = "The ARN of the key that you wish to use if encrypting at rest"
  type        = string
  default     = null
}

variable "snapshot_retention_limit" {
  description = "The number of days for which ElastiCache will retain automatic cache cluster snapshots before deleting them"
  type        = number
  default     = 0
}

variable "snapshot_window" {
  description = "The daily time range (in UTC) during which ElastiCache will begin taking a daily snapshot"
  type        = string
  default     = "03:00-05:00"
}

variable "maintenance_window" {
  description = "Specifies the weekly time range for when maintenance on the cache cluster is performed"
  type        = string
  default     = "sun:05:00-sun:09:00"
}

variable "notification_topic_arn" {
  description = "An Amazon Resource Name (ARN) of an SNS topic to send ElastiCache notifications to"
  type        = string
  default     = null
}

variable "auto_minor_version_upgrade" {
  description = "Specifies whether minor version engine upgrades will be applied automatically"
  type        = bool
  default     = true
}

variable "log_delivery_configuration" {
  description = "Log delivery configuration for the replication group"
  type = list(object({
    destination      = string
    destination_type = string
    log_format       = string
    log_type         = string
  }))
  default = []
}

variable "description" {
  description = "Description for the replication group"
  type        = string
  default     = null
}

variable "sg_description" {
  type        = string
  default     = null
  description = "The description of the security group for ElastiCache"
}

