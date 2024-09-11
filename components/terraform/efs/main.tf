module "efs" {
  source = "./modules/efs"

  count  = var.enabled ? 1 : 0
  name = var.name
  sg_description = var.sg_description

  encrypted = var.encrypted
  lifecycle_policy = var.lifecycle_policy
  performance_mode = var.performance_mode
  throughput_mode = var.throughput_mode
  vpc_subnet_ids = var.vpc_subnet_ids
  vpc_id = var.vpc_id
}