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
  tags                      = var.tags

  enabled             = var.enabled
  namespace           = var.namespace
  tenant              = var.tenant
  environment         = var.environment
  stage               = var.stage
  delimiter           = var.delimiter
  attributes          = var.attributes
  labels_as_tags      = var.labels_as_tags
  additional_tag_map  = var.additional_tag_map
  label_order         = var.label_order
  regex_replace_chars = var.regex_replace_chars
  id_length_limit     = var.id_length_limit
  label_key_case      = var.label_key_case
  label_value_case    = var.label_value_case
  descriptor_formats  = var.descriptor_formats
  context             = module.this.context
}

