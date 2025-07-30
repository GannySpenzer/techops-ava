# output "queue_ids" {
#   description = "IDs of the SQS queues"
#   value       = module.sqs_queue.queue_ids
# }

# output "queue_arns" {
#   description = "ARNs of the SQS queues"
#   value       = module.sqs_queue.queue_arns
# }

# output "queue_names" {
#   description = "Names of the SQS queues"
#   value       = module.sqs_queue.queue_names
# }

# output "queue_urls" {
#   description = "URLs of the SQS queues"
#   value       = module.sqs_queue.queue_urls
# }

# output "dlq_ids" {
#   description = "IDs of the Dead Letter Queues"
#   value       = module.sqs_queue.dlq_ids
# }

# output "dlq_arns" {
#   description = "ARNs of the Dead Letter Queues"
#   value       = module.sqs_queue.dlq_arns
# }

# output "dlq_names" {
#   description = "Names of the Dead Letter Queues"
#   value       = module.sqs_queue.dlq_names
# }

# output "dlq_urls" {
#   description = "URLs of the Dead Letter Queues"
#   value       = module.sqs_queue.dlq_urls
# }


output "sqs" {
    value = module.sqs_queue.this_queue
}
