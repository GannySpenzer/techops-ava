output "queue_ids" {
  description = "IDs of the SQS queues"
  value       = var.enabled ? module.sqs_queue[0].queue_ids : {}
}

output "queue_arns" {
  description = "ARNs of the SQS queues"
  value       = var.enabled ? module.sqs_queue[0].queue_arns : {}
}

output "queue_names" {
  description = "Names of the SQS queues"
  value       = var.enabled ? module.sqs_queue[0].queue_names : {}
}

output "queue_urls" {
  description = "URLs of the SQS queues"
  value       = var.enabled ? module.sqs_queue[0].queue_urls : {}
}

output "dlq_ids" {
  description = "IDs of the Dead Letter Queues"
  value       = var.enabled ? module.sqs_queue[0].dlq_ids : {}
}

output "dlq_arns" {
  description = "ARNs of the Dead Letter Queues"
  value       = var.enabled ? module.sqs_queue[0].dlq_arns : {}
}

output "dlq_names" {
  description = "Names of the Dead Letter Queues"
  value       = var.enabled ? module.sqs_queue[0].dlq_names : {}
}

output "dlq_urls" {
  description = "URLs of the Dead Letter Queues"
  value       = var.enabled ? module.sqs_queue[0].dlq_urls : {}
}
