# Notes — Multi-Instance EC2 Module

## Implementation
- All five EC2 definitions come from one `instances` map input variable.
- `for_each` creates instances; no five separately hardcoded resource blocks are used.
- Two resource blocks are intentional: Terraform lifecycle meta-arguments cannot be conditionally set for individual instances in one `for_each` resource.
- `aws_instance.protected` receives only the map entry with `protect = true` and has `prevent_destroy = true`. The other four use `aws_instance.standard`.
- Variable validation requires exactly five instances and exactly one protected instance.
- Outputs return maps keyed by instance name.

## Protected instance and rationale
`batch-prod-01` is protected. It represents a production batch-processing host, so accidental Terraform destruction could interrupt scheduled processing or affect data workflows. `prevent_destroy` is a Terraform plan/apply guardrail.

To intentionally replace or destroy it, protection must be deliberately changed in code and the plan reviewed. Do not remove the protection casually.

## Before applying
1. Replace the AMI input with an AMI valid in the chosen region.
2. Create all five named EC2 key pairs in that region first.
3. The basic example defaults to subnet `subnet-07fc0fd9808fcf81b` and security group `sg-0b790cd8d2cb7ea53` in `us-east-1`. Override these values when using a different VPC or region. The module does not create networking resources or rely on a default VPC.
4. Choose a security group with only the ingress and egress access the instances need. The configured default security group does not allow SSH from the internet.
5. Confirm instance types and EBS volume types are available in the selected Availability Zone.
6. The example includes io1 and io2 volumes with IOPS values. (IO1 and IO2 not available in Free tier account, so I choose GP3 and GP2 volume)
7. `prevent_destroy` does not protect against deletion outside Terraform or replace backups.

## Run the example
Create the remote-state resources first. S3 bucket names are globally unique, so choose an available name:

```bash
cd backend-bootstrap
terraform init
terraform apply -var='state_bucket_name=YOUR_GLOBALLY_UNIQUE_BUCKET_NAME'  #eshandevopsnit
terraform output
```

Keep the bootstrap directory's local state file safe; it manages the bucket and lock table that store the application state.

Then configure the example to use the bucket and table created above. Replace the bucket placeholder with `state_bucket_name` from the bootstrap output:

```bash
cd examples/basic
terraform init -migrate-state \
  -backend-config='bucket=YOUR_GLOBALLY_UNIQUE_BUCKET_NAME' \
  -backend-config='key=ec2-fleet/terraform.tfstate' \
  -backend-config='region=us-east-1' \
  -backend-config='dynamodb_table=ec2-fleet-terraform-locks'
terraform fmt -recursive
terraform validate
terraform plan -var='ami_id=ami-REPLACE_WITH_REAL_ID'
terraform apply -var='ami_id=ami-REPLACE_WITH_REAL_ID'
```

**Review the plan before applying. **
