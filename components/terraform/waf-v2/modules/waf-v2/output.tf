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

