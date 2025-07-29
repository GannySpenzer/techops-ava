resource "aws_cloudwatch_event_bus" "this" {
  for_each           = var.enabled ? var.event_bus : {}
  name               = each.value.name
  description        = each.value.description
  event_source_name  = each.value.event_source_name
  kms_key_identifier = each.value.kms_key_identifier
  tags               = each.value.tags
}

resource "aws_cloudwatch_event_rule" "this" {
  for_each           = var.enabled ? var.event_rules : {}
  name               = each.value.name
  description        = each.value.description
  event_bus_name     = each.value.event_bus_name
  
  event_pattern      = each.value.event_pattern
  schedule_expression = try(each.value.schedule_expression, null)
  
  state = try(each.value.state, "ENABLED")
  tags  = try(each.value.tags, {})
  
  depends_on = [aws_cloudwatch_event_bus.this]
}

resource "aws_cloudwatch_event_target" "this" {
  for_each = var.enabled ? {
    for target_combo in flatten([
      for rule_key, rule in var.event_rules : [
        for target_key, target in try(rule.targets, {}) : {
          key         = "${rule_key}-${target_key}"
          rule_key    = rule_key
          target_key  = target_key
          target      = target
          rule_name   = rule.name
          event_bus_name = rule.event_bus_name
        }
      ]
    ]) : target_combo.key => target_combo
  } : {}

  rule           = aws_cloudwatch_event_rule.this[each.value.rule_key].name
  event_bus_name = each.value.event_bus_name
  target_id      = each.value.target.target_id
  arn            = each.value.target.arn
  
  input      = try(each.value.target.input, null)
  input_path = try(each.value.target.input_path, null)
  role_arn   = try(each.value.target.role_arn, null)
  
  dynamic "input_transformer" {
    for_each = try(each.value.target.input_transformer, null) != null ? [each.value.target.input_transformer] : []
    content {
      input_paths    = try(input_transformer.value.input_paths, {})
      input_template = input_transformer.value.input_template
    }
  }
  
  dynamic "sqs_parameters" {
    for_each = try(each.value.target.sqs_parameters, null) != null ? [each.value.target.sqs_parameters] : []
    content {
      message_group_id = try(sqs_parameters.value.message_group_id, null)
    }
  }
  
  dynamic "ecs_parameters" {
    for_each = try(each.value.target.ecs_parameters, null) != null ? [each.value.target.ecs_parameters] : []
    content {
      task_definition_arn = ecs_parameters.value.task_definition_arn
      launch_type         = try(ecs_parameters.value.launch_type, "EC2")
      task_count          = try(ecs_parameters.value.task_count, 1)
      platform_version    = try(ecs_parameters.value.platform_version, null)
      group               = try(ecs_parameters.value.group, null)
      
      dynamic "network_configuration" {
        for_each = try(ecs_parameters.value.network_configuration, null) != null ? [ecs_parameters.value.network_configuration] : []
        content {
          subnets          = network_configuration.value.subnets
          security_groups  = try(network_configuration.value.security_groups, null)
          assign_public_ip = try(network_configuration.value.assign_public_ip, false)
        }
      }
      
      dynamic "placement_constraints" {
        for_each = try(ecs_parameters.value.placement_constraints, [])
        content {
          type       = placement_constraints.value.type
          expression = try(placement_constraints.value.expression, null)
        }
      }
    }
  }
  
  dynamic "batch_parameters" {
    for_each = try(each.value.target.batch_parameters, null) != null ? [each.value.target.batch_parameters] : []
    content {
      job_definition = batch_parameters.value.job_definition
      job_name      = batch_parameters.value.job_name
      
      dynamic "array_properties" {
        for_each = try(batch_parameters.value.array_properties, null) != null ? [batch_parameters.value.array_properties] : []
        content {
          size = array_properties.value.size
        }
      }
      
      dynamic "retry_strategy" {
        for_each = try(batch_parameters.value.retry_strategy, null) != null ? [batch_parameters.value.retry_strategy] : []
        content {
          attempts = retry_strategy.value.attempts
        }
      }
    }
  }
  
  dynamic "kinesis_parameters" {
    for_each = try(each.value.target.kinesis_parameters, null) != null ? [each.value.target.kinesis_parameters] : []
    content {
      partition_key_path = try(kinesis_parameters.value.partition_key_path, null)
    }
  }
  
  dynamic "run_command_parameters" {
    for_each = try(each.value.target.run_command_parameters, null) != null ? [each.value.target.run_command_parameters] : []
    content {
      dynamic "run_command_targets" {
        for_each = run_command_parameters.value.run_command_targets
        content {
          key    = run_command_targets.value.key
          values = run_command_targets.value.values
        }
      }
    }
  }
  
  dynamic "http_parameters" {
    for_each = try(each.value.target.http_parameters, null) != null ? [each.value.target.http_parameters] : []
    content {
      header_parameters        = try(http_parameters.value.header_parameters, {})
      query_string_parameters = try(http_parameters.value.query_string_parameters, {})
      path_parameter_values   = try(http_parameters.value.path_parameter_values, [])
    }
  }
  
  dynamic "dead_letter_config" {
    for_each = try(each.value.target.dead_letter_config, null) != null ? [each.value.target.dead_letter_config] : []
    content {
      arn = dead_letter_config.value.arn
    }
  }
  
  dynamic "retry_policy" {
    for_each = try(each.value.target.retry_policy, null) != null ? [each.value.target.retry_policy] : []
    content {
      maximum_event_age_in_seconds = try(retry_policy.value.maximum_event_age_in_seconds, 86400)
      maximum_retry_attempts      = try(retry_policy.value.maximum_retry_attempts, 185)
    }
  }

  depends_on = [aws_cloudwatch_event_rule.this]
}



