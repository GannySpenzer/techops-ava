output "eventbridge_bus_name" {
  description = "The EventBridge custom bus name"
  value       = module.eventbridge.eventbridge_bus_name
}

output "eventbridge_bus_arn" {
  description = "The EventBridge custom bus ARN"
  value       = module.eventbridge.eventbridge_bus_arn
}

output "eventbridge_rule_arns" {
  description = "The EventBridge rule ARNs"
  value       = module.eventbridge.eventbridge_rule_arns
}

output "eventbridge_targets" {
  description = "The EventBridge targets"
  value       = module.eventbridge.eventbridge_targets
}
