locals {
  enabled = coalesce(var.enabled, module.this.enabled, true)
  name = "${module.this.name}"
}


resource "aws_s3_bucket" "default" {
  count = local.enabled ? 1 : 0

  bucket = "${module.this.id}-logs"
}

module "tfstate_backend" {
  source = "cloudposse/tfstate-backend/aws"
  version   = "1.5.0"
  
  name = local.name

  force_destroy = true

  s3_bucket_name = var.s3_bucket_name
  bucket_enabled   = var.bucket_enabled
  dynamodb_enabled = var.dynamodb_enabled
  role_arn = var.role_arn

  logging = [
    {
      target_bucket = one(aws_s3_bucket.default[*].id)
      target_prefix = "tfstate/"
    }
  ]
  terraform_backend_config_file_path = "."
  terraform_backend_config_file_name = "backend.tf"
  
  bucket_ownership_enforced_enabled = true

  s3_replication_enabled = true
  s3_replica_bucket_arn  = var.s3_replica_bucket_arn

  context = module.this.context
}
