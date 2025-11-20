output "web_acl_id" {
  description = "The ID of the WAF WebACL"
  value       = try(module.waf_v2[0].web_acl_id, null)
}

output "web_acl_arn" {
  description = "The ARN of the WAF WebACL"
  value       = try(module.waf_v2[0].web_acl_arn, null)
}

output "web_acl_capacity" {
  description = "The capacity (WCUs) currently being used by this web ACL"
  value       = try(module.waf_v2[0].web_acl_capacity, null)
}

output "web_acl_name" {
  description = "The name of the WAF WebACL"
  value       = try(module.waf_v2[0].web_acl_name, null)
}

