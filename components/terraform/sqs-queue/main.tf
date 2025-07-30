module "sqs_queue" {
  source = "./modules/sqs-queue"

  enabled = var.enabled
  queues  = var.queues

  context = module.this.context
}
