terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

variable "account_a_id" {
  type    = string
  default = "716904822424"
}

variable "bucket_name" {
  type    = string
  default = "eshandevopsnit1"
}

resource "aws_iam_role" "roleC" {
  name = "roleC"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid = "TrustOnlyRoleBFromAccountA"
      Effect = "Allow"
      Principal = {
        AWS = "arn:aws:iam::${var.account_a_id}:role/roleB"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "roleC_single_bucket" {
  name = "FullAccessToOneBucketOnly"
  role = aws_iam_role.roleC.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "BucketLevelActions"
        Effect   = "Allow"
        Action   = "s3:*"
        Resource = "arn:aws:s3:::${var.bucket_name}"
      },
      {
        Sid      = "ObjectLevelActions"
        Effect   = "Allow"
        Action   = "s3:*"
        Resource = "arn:aws:s3:::${var.bucket_name}/*"
      }
    ]
  })
}

output "roleC_arn" {
  value = aws_iam_role.roleC.arn
}
