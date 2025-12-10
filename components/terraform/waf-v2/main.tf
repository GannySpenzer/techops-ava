module "waf_v2" {
  source = "./modules/waf-v2"

  count  = var.enabled ? 1 : 0
  name   = var.name
  scope  = var.scope
  region = var.region

  default_action            = var.default_action
  rules                     = var.rules
  visibility_config         = var.visibility_config
  association_resource_arns = var.association_resource_arns
  logging_configuration     = var.logging_configuration
  tags                      = var.tags
}

