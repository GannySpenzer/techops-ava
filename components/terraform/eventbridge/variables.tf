variable "enabled" {
  description = "Enable or disable the module"
  type        = bool
  default     = true
}

variable "event_bus" {
  description = "Configuration for the EventBridge event bus"
  type = object({
    name                = string
    description         = optional(string, "")
    event_source_name    = optional(string, "")
    region               = optional(string, "us-east-1")
    kms_key_identifier   = optional(string, "")
    tags                 = optional(map(string), {})
  })
}

variable "event_rules" {
  description = "Configuration for EventBridge rules and their targets"
  type = map(object({
    name                = string
    description         = optional(string, "")
    event_bus_name      = string
    event_pattern       = optional(string, null)
    schedule_expression = optional(string, null)
    state               = optional(string, "ENABLED")
    tags                = optional(map(string), {})
    
    targets = optional(map(object({
      target_id    = string
      arn          = string
      input        = optional(string, null)
      input_path   = optional(string, null)
      role_arn     = optional(string, null)
      
      input_transformer = optional(object({
        input_paths    = optional(map(string), {})
        input_template = string
      }), null)
      
      sqs_parameters = optional(object({
        message_group_id = optional(string, null)
      }), null)
      
      ecs_parameters = optional(object({
        task_definition_arn = string
        launch_type         = optional(string, "EC2")
        task_count          = optional(number, 1)
        platform_version    = optional(string, null)
        group               = optional(string, null)
        network_configuration = optional(object({
          subnets          = list(string)
          security_groups  = optional(list(string), [])
          assign_public_ip = optional(bool, false)
        }), null)
        placement_constraints = optional(list(object({
          type       = string
          expression = optional(string, null)
        })), [])
      }), null)
      
      batch_parameters = optional(object({
        job_definition   = string
        job_name        = string
        array_properties = optional(object({
          size = number
        }), null)
        retry_strategy = optional(object({
          attempts = number
        }), null)
      }), null)
      
      kinesis_parameters = optional(object({
        partition_key_path = optional(string, null)
      }), null)
      
      run_command_parameters = optional(object({
        run_command_targets = list(object({
          key    = string
          values = list(string)
        }))
      }), null)
      
      http_parameters = optional(object({
        header_parameters        = optional(map(string), {})
        query_string_parameters = optional(map(string), {})
        path_parameter_values   = optional(list(string), [])
      }), null)
      
      dead_letter_config = optional(object({
        arn = string
      }), null)
      
      retry_policy = optional(object({
        maximum_event_age_in_seconds = optional(number, 86400)
        maximum_retry_attempts      = optional(number, 185)
      }), null)
    })), {})
  }))
  default = {}
}


