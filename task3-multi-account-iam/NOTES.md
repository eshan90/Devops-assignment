# NOTES — Task 3: Multi-Account IAM & Cross-Account Access

## Implemented configuration

### Account A (`000000000000` is a placeholder) #716904822424 account A
- `group1`: users `engine` and `ci`. No IAM console login profiles are created for them, so this example does not provision console-password sign-in. The task's "CLI/programmatic-only" mode is represented by omitting console login profiles.
- `group2`: users `alex` and `sam` (the two named users selected for the task). Console login profiles are created with forced password reset. They can also use CLI when programmatic credentials are provisioned through an approved method.
- `roleA`: attaches AWS managed `AdministratorAccess` and an explicit `Deny` for `iam:*`. Explicit Deny overrides the managed policy's Allow.
- `roleB`: its only identity permission is `sts:AssumeRole` on the exact Account B `roleC` ARN. Its trust policy delegates assumption to Account A principals, subject to their own identity policy allowing `sts:AssumeRole` on roleB. The task does not specify which Account A callers should be able to assume roleB.

### Account B (`111111111111` is a placeholder) #118150335977 account B
- `roleC` has `s3:*` permissions scoped to one named bucket ARN and its object ARN.
- Its trust policy names the exact Account A `roleB` ARN, not Account A root.

## Direct answers

### 1. Would you actually give `engine` and `ci` IAM users with access keys in production?

No, not as the default production design. Prefer workload identity and short-lived credentials:
- AWS workloads on EC2, ECS or EKS should use instance profiles, task roles, or workload identity (EKS Pod Identity / IRSA).
- GitHub Actions and other external CI systems should use OIDC federation to assume a narrowly scoped IAM role.
- Human access should use IAM Identity Center or another federation provider, MFA, and role-based access.

This avoids long-lived secrets, reduces key leakage risk, and improves centralized revocation and auditability. If a legacy system truly requires IAM user keys, create a dedicated non-human user, grant least privilege, store keys in a secrets manager, rotate them, monitor their use, and never commit them to source control.

### 2. In roleC's trust policy, why does it matter whether you trust Account A root vs. roleB's specific ARN?

Trusting `arn:aws:iam::000000000000:root` delegates trust to the Account A account. It does not mean only the root user can assume the role: other principals in Account A can be authorized through their own identity policies when the trust policy delegates to the account.

Trusting `arn:aws:iam::000000000000:role/roleB` narrows the trusted principal to that exact role. Other Account A users and roles cannot directly assume roleC merely because they belong to Account A. They must first obtain roleB credentials; roleB's own policy then allows it to assume only roleC.

Cross-account assumption requires both sides: the caller needs an identity-based `sts:AssumeRole` Allow, and the target role's trust policy must trust that caller. Explicit denies, SCPs, permission boundaries, and session policies can still block access.

## Important caveats
- Replace both placeholder account IDs with real 12-digit AWS account IDs. ** (# account A=716904822424 and #account B = 118150335977 )**
- Replace `replace-with-unique-bucket-name` with a globally unique S3 bucket name. **#(eshandevopsnit1)**
- This example creates no access keys and attaches no service permissions to group1/group2; the task specifies access mode and membership but not their required AWS service permissions. Add least-privilege group policies based on actual duties.
- `roleB`'s trust policy uses Account A root as the account-principal delegation pattern because the task does not name roleB callers. This does not by itself grant every Account A principal access; each caller still needs permission to assume roleB. For tighter caller control, trust named caller role/user ARNs instead.
- `roleA` trust likewise delegates to Account A; add an explicit narrower trust principal if required.
- Console passwords are sensitive Terraform inputs. Do not commit them or a `terraform.tfvars` containing them. For production, prefer IAM Identity Center rather than IAM user login profiles.
- `s3:*` is broad but scoped to the one bucket and its objects. Bucket policies, KMS key policies, SCPs and explicit denies may further restrict effective access.
- Apply Account A and Account B configurations with credentials for their respective accounts. Review plans before applying.
