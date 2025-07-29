module "eventbridge" {
  source = "./modules/eventbridge"

  count   = var.enabled ? 1 : 0
  enabled = var.enabled
  
  event_bus = var.event_bus
  event_rules = var.event_rules
}
