locals {
  github_app_secrets = {
    id = var.github_app_id
    key = jsondecode(data.aws_secretsmanager_secret_version.github_app_secret_version.secret_string)["key"]
    }
}

module "github_runner" {
  source = "./modules/terraform-aws-github-runner"
  
  efs                                = var.efs
  github_app_secrets                 = local.github_app_secrets
  github_organization                = var.github_organization
  github_organization_runner_enabled = var.github_organization_runner_enabled
  instance_lifecycle_type            = var.instance_lifecycle_type
  instance_types                     = var.instance_types
  key_pair_name                      = var.key_pair_name
  log_retention                      = var.log_retention
  delay_webhook_event                = var.delay_webhook_event
  instance_ami_name                  = var.instance_ami_name
  runner_binaries_path               = "${path.module}/dist"
  runner_additional_security_group_ids = var.runner_additional_security_group_ids
  runner_role_arns                   = var.runner_role_arns
  runner_ephemeral_mode_enabled      = var.runner_ephemeral_mode_enabled
  runner_maximum_count               = var.runner_maximum_count
  runner_min_running_time            = var.runner_min_running_time
  runner_pool_config                 = var.runner_pool_config
  runner_labels                      = var.runner_labels
  userdata_enabled                   = var.userdata_enabled
  vpc_id                             = var.vpc_id
  vpc_subnet_ids                     = var.vpc_subnet_ids
}

data "aws_secretsmanager_secret" "github_app_secret" {
  name = var.github_app_secret_sm_name
}

data "aws_secretsmanager_secret_version" "github_app_secret_version" {
  secret_id = data.aws_secretsmanager_secret.github_app_secret.id
}

# output "userdata_post_install" {
#   value = module.github_runner.userdata_post_install
# }