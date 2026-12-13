terraform {
  required_version = ">= 1.5.0"
  required_providers { aws = { source = "hashicorp/aws", version = ">= 5.0" } }
}
provider "aws" { region = "us-east-1" }

variable "account_a_id" {
  type    = string
  default = "716904822424"
}
variable "account_b_id" {
  type    = string
  default = "118150335977"
}
variable "alex_console_password" {
  type      = string
  sensitive = true
}
variable "sam_console_password" {
  type      = string
  sensitive = true
}
resource "aws_iam_user" "engine" { name = "engine" }
resource "aws_iam_user" "ci" { name = "ci" }
resource "aws_iam_user" "alex" { name = "alex" }
resource "aws_iam_user" "sam" { name = "sam" }

resource "aws_iam_group" "group1" { name = "group1" }
resource "aws_iam_group" "group2" { name = "group2" }

resource "aws_iam_group_membership" "group1" {
  name  = "group1-members"
  group = aws_iam_group.group1.name
  users = [aws_iam_user.engine.name, aws_iam_user.ci.name]
}
resource "aws_iam_group_membership" "group2" {
  name  = "group2-members"
  group = aws_iam_group.group2.name
  users = [aws_iam_user.alex.name, aws_iam_user.sam.name]
}

# No login profiles for engine/ci: no IAM console password is provisioned.
resource "aws_iam_user_login_profile" "alex" {
  user                    = aws_iam_user.alex.name
  password_length         = 8   # Optional (default is 20)
  password_reset_required = false
}
resource "aws_iam_user_login_profile" "sam" {
  user                    = aws_iam_user.sam.name
 password_length         = 8  # Optional (default is 20)
  password_reset_required = false
}
output "sam_console_password" {
  value     = aws_iam_user_login_profile.sam.password
  sensitive = true
}
output "alex_console_password" {
  value     = aws_iam_user_login_profile.alex.password
  sensitive = true
}

data "aws_iam_policy_document" "account_trust" {
  statement {
    effect = "Allow"
    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${var.account_a_id}:root"]
    }
    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "roleA" {
  name               = "roleA"
  assume_role_policy = data.aws_iam_policy_document.account_trust.json
}
resource "aws_iam_role_policy_attachment" "roleA_admin" {
  role       = aws_iam_role.roleA.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}
resource "aws_iam_role_policy" "roleA_deny_iam" {
  name = "DenyAllIAM"
  role = aws_iam_role.roleA.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Deny"
      Action   = "iam:*"
      Resource = "*"
    }]
  })
}

resource "aws_iam_role" "roleB" {
  name               = "roleB"
  assume_role_policy = data.aws_iam_policy_document.account_trust.json
}
resource "aws_iam_role_policy" "roleB_assume_roleC_only" {
  name = "AssumeOnlyRoleC"
  role = aws_iam_role.roleB.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "sts:AssumeRole"
      Resource = "arn:aws:iam::${var.account_b_id}:role/roleC"
    }]
  })
}

output "roleA_arn" { value = aws_iam_role.roleA.arn }
output "roleB_arn" { value = aws_iam_role.roleB.arn }

