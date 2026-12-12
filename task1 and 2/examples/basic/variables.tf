variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "subnet_id" {
  description = "Subnet ID for EC2 instances in aws_region."
  type        = string
  default     = "subnet-07fc0fd9808fcf81b"
}

variable "vpc_security_group_ids" {
  description = "Security group IDs in the VPC containing subnet_id."
  type        = list(string)
  default     = ["sg-0b790cd8d2cb7ea53"]
}

variable "ami_id" {
  description = "Valid AMI ID in the selected region."
  type        = string
}
variable "owner" {
  type    = string
  default = "platform-team"
}
