output "state_bucket_name" {
  description = "S3 bucket name to configure in the example's S3 backend."
  value       = aws_s3_bucket.terraform_state.id
}

output "lock_table_name" {
  description = "DynamoDB table name to configure in the example's S3 backend."
  value       = aws_dynamodb_table.terraform_state_lock.name
}

output "aws_region" {
  description = "Region containing the state bucket and lock table."
  value       = var.aws_region
}
