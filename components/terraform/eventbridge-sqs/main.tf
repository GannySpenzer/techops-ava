module "eventbridge" {
  source = "terraform-aws-modules/eventbridge/aws"

  bus_name = var.bus_name

  attach_sqs_policy = var.attach_sqs_policy
  sqs_target_arns   = var.sqs_target_arns

  role_name = var.iam_role_name != null ? var.iam_role_name : "${var.bus_name}-${var.region}"
  
  rules   = var.rules
  targets = var.targets

  tags = module.this.tags
}
