

module "sqs_queue" {
  source = "./modules/sqs-queue"

  enabled = var.enabled
  queues  = var.queues
  region = var.region
  context = module.this.context
}
