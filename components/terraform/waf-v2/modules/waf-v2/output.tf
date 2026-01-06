output "web_acl_id" {
  description = "The ID of the WAF WebACL"
  value       = try(aws_wafv2_web_acl.main[0].id, null)
}

output "web_acl_arn" {
  description = "The ARN of the WAF WebACL"
  value       = try(aws_wafv2_web_acl.main[0].arn, null)
}

output "web_acl_capacity" {
  description = "The capacity (WCUs) currently being used by this web ACL"
  value       = try(aws_wafv2_web_acl.main[0].capacity, null)
}

output "web_acl_name" {
  description = "The name of the WAF WebACL"
  value       = try(aws_wafv2_web_acl.main[0].name, null)
}

output "web_acl_association_ids" {
  description = "The IDs of the WAF WebACL associations"
  value       = try(aws_wafv2_web_acl_association.main[*].id, [])
}

output "log_group_name" {
  description = "The name of the CloudWatch Log Group for WAF logging (if enabled)"
  value       = try(aws_cloudwatch_log_group.waf[0].name, null)
}

output "log_group_arn" {
  description = "The ARN of the CloudWatch Log Group for WAF logging (if enabled)"
  value       = try(aws_cloudwatch_log_group.waf[0].arn, null)
}

