locals {
  enabled  = coalesce(var.enabled, module.this.enabled, true)
  waf_name = coalesce(var.name, module.this.name, "waf-v2")

  merged_tags = merge(
    module.this.tags,
    var.tags
  )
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

            dynamic "excluded_rule" {
              for_each = try(managed_rule_group_statement.value.excluded_rule, [])
              content {
                name = excluded_rule.value.name
              }
            }
          }
        }

        # Rule group reference statement
        dynamic "rule_group_reference_statement" {
          for_each = rule.value.statement.rule_group_reference_statement != null ? [rule.value.statement.rule_group_reference_statement] : []
          content {
            arn = rule_group_reference_statement.value.arn

            dynamic "excluded_rule" {
              for_each = try(rule_group_reference_statement.value.excluded_rule, [])
              content {
                name = excluded_rule.value.name
              }
            }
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

