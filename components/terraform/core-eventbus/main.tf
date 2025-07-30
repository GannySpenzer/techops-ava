module "sqs_queue" {
  source = "../sqs-queue/modules/sqs-queue"

  count   = var.enabled ? 1 : 0
  enabled = var.enabled
  queues  = var.queues
}
