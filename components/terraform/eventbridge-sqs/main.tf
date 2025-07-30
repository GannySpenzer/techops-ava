module "eventbridge" {
  source = "terraform-aws-modules/eventbridge/aws"

  bus_name = var.bus_name

  attach_sqs_policy = var.attach_sqs_policy
  sqs_target_arns   = var.sqs_target_arns

  rules   = var.rules
  targets = var.targets

  tags = module.this.tags
}
