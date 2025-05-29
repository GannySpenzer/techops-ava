locals {
  enabled   = coalesce(var.enabled, module.this.enabled, true)
  role_name = var.role_name
  resolved_customer_managed_policy_arns = {
    for name, policy in var.customer_managed_policies : name => {
      name        = policy.name
      description = try(policy.description, "")
      path        = try(policy.path, "/")
      policy      = can(fileexists("${path.cwd}/${policy.policy}")) && endswith("${path.cwd}/${policy.policy}", ".json") ? file("${path.cwd}/${policy.policy}") : "${path.cwd}/${policy.policy}"
    }
  }
}

module "iam_label" {
  source  = "cloudposse/label/null"
  version = "0.25.0"

  enabled = local.enabled
  tags = {
    "iac"    = "terraform"
    "module" = "iam"
  }
  context = module.this.context
}

resource "aws_iam_role" "this" {
  name                 = local.role_name
  assume_role_policy   = var.assume_role_policy_string
  description          = var.description
  max_session_duration = var.max_session_duration
  path                 = var.path
  tags                 = module.iam_label.tags
}

resource "aws_iam_policy" "customer_managed" {
  for_each = local.resolved_customer_managed_policy_arns

  name        = each.value.name
  path        = each.value.path
  description = each.value.description
  policy      = each.value.policy
  tags        = module.iam_label.tags
}

resource "aws_iam_role_policy_attachment" "customer_managed" {
  for_each = aws_iam_policy.customer_managed

  role       = aws_iam_role.this.name
  policy_arn = each.value.arn
  depends_on = [aws_iam_role.this, aws_iam_policy.customer_managed]
}

resource "aws_iam_role_policy_attachment" "aws_managed" {
  for_each   = toset(var.managed_policy_arns)
  role       = aws_iam_role.this.name
  policy_arn = each.value
  depends_on = [aws_iam_role.this]
}
