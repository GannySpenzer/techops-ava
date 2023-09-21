

module "github_runner" {
  source = "colbynh/github-runner/aws"
  version = "0.3.0"
  
  github_app_secrets                 = var.github_app_secrets
  github_organization                = var.github_organization
  github_organization_runner_enabled = var.github_organization_runner_enabled
  instance_lifecycle_type            = var.instance_lifecycle_type
  key_pair_name                      = var.key_pair_name
  runner_ephemeral_mode_enabled      = var.runner_ephemeral_mode_enabled
  runner_maximum_count               = var.runner_maximum_count
  runner_pool_config                 = var.runner_pool_config
  runner_labels                      = var.runner_labels
  runner_version                     = var.runner_version
  instance_types                     = var.instance_types
  log_retention                      = var.log_retention
  vpc_id                             = var.vpc_id
  vpc_subnet_ids                     = var.vpc_subnet_ids
}
