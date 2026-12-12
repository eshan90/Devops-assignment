variable "aws_region" {
  description = "AWS region for the Terraform state bucket and lock table."
  type        = string
  default     = "us-east-1"
}

variable "state_bucket_name" {
  description = "Globally unique S3 bucket name for Terraform state."
  type        = string

  validation {
    condition = (
      length(var.state_bucket_name) >= 3 &&
      length(var.state_bucket_name) <= 63 &&
      can(regex("^[a-z0-9][a-z0-9.-]*[a-z0-9]$", var.state_bucket_name)) &&
      !can(regex("\\.\\.", var.state_bucket_name))
    )
    error_message = "Use a globally unique S3 bucket name of 3-63 lowercase letters, numbers, dots, or hyphens; it must start and end with a letter or number."
  }
}

variable "lock_table_name" {
  description = "DynamoDB table name used to lock Terraform state."
  type        = string
  default     = "ec2-fleet-terraform-locks"
}
