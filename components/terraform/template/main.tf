module "name" {
  source = "./modules/efs"

  count  = var.enabled ? 1 : 0
  name = var.name
}