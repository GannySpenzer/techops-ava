module "name" {
  source = "./modules/<name>"

  count  = var.enabled ? 1 : 0
  name = var.name
}
