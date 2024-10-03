locals {
  vpc_name = coalesce(var.name, module.vpc_label.name)
  public_subnet_tags = { for tag in var.subnets.public_subnets_additional_tags : tag.name => tag.value }
  private_subnet_tags = { for tag in var.subnets.private_subnets_additional_tags : tag.name => tag.value }
}

module "vpc_label" {
  source  = "cloudposse/label/null"
  version = "0.25.0"

  context = module.this.context
}

module "vpc" {
  source = "cloudposse/vpc/aws"
  version     = "2.1.1"
  enabled = module.vpc_label.enabled
  namespace = module.vpc_label.namespace
  stage     = module.vpc_label.stage
  name      = var.name

  ipv4_primary_cidr_block = var.cidr_block

  assign_generated_ipv6_cidr_block = false
}

module "dynamic_subnets" {
  source = "cloudposse/dynamic-subnets/aws"
  version     = "2.4.2"
  namespace          = module.vpc_label.namespace
  stage              = module.vpc_label.stage
  name               = var.subnets.name
  availability_zones = var.subnets.availability_zones
  vpc_id             = module.vpc.vpc_id
  igw_id             = [module.vpc.igw_id]
  ipv4_cidr_block     = [module.vpc.vpc_cidr_block]
  public_subnets_additional_tags = local.public_subnet_tags
  private_subnets_additional_tags = local.private_subnet_tags
}