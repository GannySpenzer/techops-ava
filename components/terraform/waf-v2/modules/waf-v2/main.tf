locals {
  enabled  = coalesce(var.enabled, module.this.enabled, true)
  waf_name = coalesce(var.name, module.this.name, "waf-v2")

  merged_tags = merge(
    module.this.tags,
    var.tags
  )

  # Process redacted_fields to ensure only one field type per entry
  processed_redacted_fields = [
    for field in try(var.logging_configuration.redacted_fields, []) : {
      single_header         = field.single_header
      single_query_argument = field.single_query_argument
      all_query_arguments   = field.all_query_arguments
      uri_path              = field.uri_path
      query_string          = field.query_string
      method                = field.method
    }
  ]
}

resource "aws_wafv2_web_acl" "main" {
  count = local.enabled ? 1 : 0
  name  = local.waf_name
  scope = var.scope

  default_action {
    dynamic "allow" {
      for_each = var.default_action == "ALLOW" ? [1] : []
      content {}
    }
    dynamic "block" {
      for_each = var.default_action == "BLOCK" ? [1] : []
      content {}
    }
  }

  dynamic "rule" {
    for_each = var.rules
    content {
      name     = rule.value.name
      priority = rule.value.priority

      dynamic "action" {
        for_each = rule.value.action != null ? [rule.value.action] : []
        content {
          dynamic "allow" {
            for_each = action.value.allow != null ? [action.value.allow] : []
            content {}
          }
          dynamic "block" {
            for_each = action.value.block != null ? [action.value.block] : []
            content {}
          }
          dynamic "count" {
            for_each = action.value.count != null ? [action.value.count] : []
            content {}
          }
        }
      }

      dynamic "override_action" {
        for_each = rule.value.override_action != null ? [rule.value.override_action] : []
        content {
          dynamic "none" {
            for_each = override_action.value.none != null ? [override_action.value.none] : []
            content {}
          }
          dynamic "count" {
            for_each = override_action.value.count != null ? [override_action.value.count] : []
            content {}
          }
        }
      }

      statement {
        dynamic "managed_rule_group_statement" {
          for_each = rule.value.statement.managed_rule_group_statement != null ? [rule.value.statement.managed_rule_group_statement] : []
          content {
            name        = managed_rule_group_statement.value.name
            vendor_name = managed_rule_group_statement.value.vendor_name
          }
        }

        dynamic "rule_group_reference_statement" {
          for_each = rule.value.statement.rule_group_reference_statement != null ? [rule.value.statement.rule_group_reference_statement] : []
          content {
            arn = rule_group_reference_statement.value.arn
          }
        }

        dynamic "rate_based_statement" {
          for_each = rule.value.statement.rate_based_statement != null ? [rule.value.statement.rate_based_statement] : []
          content {
            limit              = rate_based_statement.value.limit
            aggregate_key_type = try(rate_based_statement.value.aggregate_key_type, "IP")

            dynamic "forwarded_ip_config" {
              for_each = try(rate_based_statement.value.forwarded_ip_config != null ? [rate_based_statement.value.forwarded_ip_config] : [], [])
              content {
                header_name       = forwarded_ip_config.value.header_name
                fallback_behavior = forwarded_ip_config.value.fallback_behavior
              }
            }
          }
        }

        dynamic "geo_match_statement" {
          for_each = rule.value.statement.geo_match_statement != null ? [rule.value.statement.geo_match_statement] : []
          content {
            country_codes = geo_match_statement.value.country_codes

            dynamic "forwarded_ip_config" {
              for_each = try(geo_match_statement.value.forwarded_ip_config != null ? [geo_match_statement.value.forwarded_ip_config] : [], [])
              content {
                header_name       = forwarded_ip_config.value.header_name
                fallback_behavior = forwarded_ip_config.value.fallback_behavior
              }
            }
          }
        }

        dynamic "ip_set_reference_statement" {
          for_each = rule.value.statement.ip_set_reference_statement != null ? [rule.value.statement.ip_set_reference_statement] : []
          content {
            arn = ip_set_reference_statement.value.arn

            dynamic "ip_set_forwarded_ip_config" {
              for_each = try(ip_set_reference_statement.value.ip_set_forwarded_ip_config != null ? [ip_set_reference_statement.value.ip_set_forwarded_ip_config] : [], [])
              content {
                header_name       = ip_set_forwarded_ip_config.value.header_name
                fallback_behavior = ip_set_forwarded_ip_config.value.fallback_behavior
                position          = ip_set_forwarded_ip_config.value.position
              }
            }
          }
        }
      }

      visibility_config {
        cloudwatch_metrics_enabled = rule.value.visibility_config.cloudwatch_metrics_enabled
        metric_name                = rule.value.visibility_config.metric_name
        sampled_requests_enabled   = rule.value.visibility_config.sampled_requests_enabled
      }
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = var.visibility_config.cloudwatch_metrics_enabled
    metric_name                = var.visibility_config.metric_name
    sampled_requests_enabled   = var.visibility_config.sampled_requests_enabled
  }

  tags = local.merged_tags
}

resource "aws_wafv2_web_acl_association" "main" {
  count        = local.enabled && length(var.association_resource_arns) > 0 ? length(var.association_resource_arns) : 0
  resource_arn = var.association_resource_arns[count.index]
  web_acl_arn  = aws_wafv2_web_acl.main[0].arn
}

# CloudWatch Log Group for WAF logging
resource "aws_cloudwatch_log_group" "waf" {
  count             = local.enabled && var.logging_configuration.enabled && length(var.logging_configuration.log_destination_configs) == 0 ? 1 : 0
  name              = "/aws/wafv2/${var.scope == "CLOUDFRONT" ? "global" : var.region}/${local.waf_name}"
  retention_in_days = try(var.logging_configuration.retention_in_days, 30)

  tags = local.merged_tags
}

# WAF Logging Configuration
resource "aws_wafv2_web_acl_logging_configuration" "main" {
  count                   = local.enabled && var.logging_configuration.enabled ? 1 : 0
  resource_arn            = aws_wafv2_web_acl.main[0].arn
  log_destination_configs = length(var.logging_configuration.log_destination_configs) > 0 ? var.logging_configuration.log_destination_configs : [aws_cloudwatch_log_group.waf[0].arn]

  # Only include redacted_fields if explicitly provided and not empty
  # Note: Each redacted_fields entry must have exactly one field type
  # For now, we only support single_header to avoid Terraform validation issues
  # Other field types can be added later if needed
  dynamic "redacted_fields" {
    for_each = try(
      length(var.logging_configuration.redacted_fields) > 0 ? var.logging_configuration.redacted_fields : [],
      []
    )
    content {
      # Only include single_header for now - other types can be added if needed
      dynamic "single_header" {
        for_each = try(redacted_fields.value.single_header != null ? [redacted_fields.value.single_header] : [], [])
        content {
          name = single_header.value.name
        }
      }
    }
  }
}

