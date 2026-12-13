Below is a Terraform snippet meant to let roleB (Account A) assume roleC(Account B). It's broken. Fix it and explain in NOTES.md, in your own words, exactly why it was failing.

data "aws_iam_policy_document" "roleC_trust" {  statement {    effect  = "Allow"    actions = ["sts:AssumeRole"]     principals {      type        = "AWS"      identifiers = ["arn:aws:iam::000000000000:user/roleB"]    }  }} 

resource "aws_iam_role" "roleC" {  name               = "roleC"  assume_role_policy = data.aws_iam_policy_document.roleC_trust.json} resource "aws_iam_role_policy" "roleC_s3" {  name = "roleC-s3-access"  role = aws_iam_role.roleC.id  policy = jsonencode({    Version = "2012-10-17"    Statement = [{      Effect   = "Allow"      Action   = "s3:*"      Resource = "*"    }]  })}

(There are two separate issues here — one in the trust policy, one in the permissions policy. Find both.)


**Answers :**

1. **Wrong trusted principal:**  IAM user ARN ending in /user/roleB. But Task 3 defines roleB as an IAM role, so the ARN must end in :role/roleB. Not with user/roleB
2. **S3 access:** s3:* with Resource = "*" grants access to all S3 buckets. Task 3 requires access to one specific bucket only.

**Fixed:**
data "aws_iam_policy_document" "roleC_trust" {
statement {
effect  = "Allow"   
actions = ["sts:AssumeRole"]
principals {      
type        = "AWS"     
identifiers = ["arn:aws:iam::000000000000:role/roleB"]   
} 
}
} 

resource "aws_iam_role" "roleC" { 
name               = "roleC" 
assume_role_policy = data.aws_iam_policy_document.roleC_trust.json
}
resource "aws_iam_role_policy" "roleC_s3" {
name = "roleC-s3-access"  
role = aws_iam_role.roleC.id  
policy = jsonencode({
Version = "2012-10-17"   
Statement = [
      {
        Effect = "Allow"
        Action = "s3:*"

        Resource = [
          "arn:aws:s3:::eshandevopsnit1",
          "arn:aws:s3:::eshandevopsnit1/*"
        ]
  }
  ]
  })
  }
