module "iam" {
  source                    = "./modules/iam"
  role_name                 = var.role_name
  assume_role_policy_file   = var.assume_role_policy_file
  assume_role_policy_string = var.assume_role_policy_string
  description               = var.description
  path                      = var.path
  managed_policy_arns       = var.managed_policy_arns
  customer_managed_policies = var.customer_managed_policies
  max_session_duration      = var.max_session_duration
}
