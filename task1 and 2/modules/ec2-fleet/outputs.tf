locals {
  instance_ids = merge(
    { for n, x in aws_instance.protected : n => x.id },
    { for n, x in aws_instance.standard : n => x.id }
  )
  private_ips = merge(
    { for n, x in aws_instance.protected : n => x.private_ip },
    { for n, x in aws_instance.standard : n => x.private_ip }
  )
}
output "instance_ids" {
  description = "Instance name to EC2 instance ID."
  value       = local.instance_ids
}
output "private_ips" {
  description = "Instance name to private IP."
  value       = local.private_ips
}
