# variable "enabled" {
#   description = "Enable or disable the module"
#   type        = bool
#   default     = true
# }

variable "queues" {
  description = "Configuration for SQS queues"
  type = map(object({
    name                              = string
    name_prefix                       = optional(string, null)
    delay_seconds                     = optional(number, 0)
    max_message_size                  = optional(number, 262144)
    message_retention_seconds         = optional(number, 345600) # 4 days
    receive_wait_time_seconds         = optional(number, 0)
    visibility_timeout_seconds        = optional(number, 30)
    
    policy                           = optional(string, null)
    queue_policy                     = optional(string, null)
    redrive_policy                   = optional(string, null)
    redrive_allow_policy             = optional(string, null)
    
    fifo_queue                       = optional(bool, false)
    content_based_deduplication      = optional(bool, false)
    deduplication_scope              = optional(string, null)
    fifo_throughput_limit            = optional(string, null)
    
    kms_master_key_id                = optional(string, null)
    kms_data_key_reuse_period_seconds = optional(number, 300)
    sqs_managed_sse_enabled          = optional(bool, true)
    
    create_dlq = optional(bool, false)
    dlq_config = optional(object({
      delay_seconds                     = optional(number, 0)
      max_message_size                  = optional(number, 262144)
      message_retention_seconds         = optional(number, 1209600) # 14 days
      receive_wait_time_seconds         = optional(number, 0)
      visibility_timeout_seconds        = optional(number, 30)
      max_receive_count                 = optional(number, 3)
      queue_policy                      = optional(string, null)
    }), {})
    
    create_alarms = optional(bool, false)
    alarm_config = optional(object({
      queue_depth_threshold = optional(number, 100)
      dlq_depth_threshold   = optional(number, 1)
      alarm_actions         = optional(list(string), [])
      ok_actions           = optional(list(string), [])
    }), {})
    
    tags = optional(map(string), {})
  }))
  default = {}
}
