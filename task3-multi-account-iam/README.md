# Task 3 — Multi-Account IAM

Two independent Terraform roots are provided:
- `account-a/`: IAM users, groups, roleA and roleB.
- `account-b/`: roleC and its one-bucket S3 policy.

The account IDs and bucket name are placeholders. Replace them before use.

Run `terraform init`, `terraform fmt`, `terraform validate`, `terraform plan`, and `terraform apply` separately in each account directory using credentials for that account. Account B's `roleC` trust policy must contain the real Account A roleB ARN after account IDs are replaced.

See `NOTES.md` for assumptions, production credential guidance, and direct answers to both required questions.
