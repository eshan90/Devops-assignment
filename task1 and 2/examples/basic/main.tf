module "ec2_fleet" {
  source = "../../modules/ec2-fleet"

  subnet_id              = var.subnet_id
  vpc_security_group_ids = var.vpc_security_group_ids

  common_tags = {
    Project   = "multi-instance-provisioning"
    ManagedBy = "Terraform"
  }

  instances = {
    web-dev-01 = {
      ami_id        = var.ami_id
      instance_type = "t3.micro"
      key_name      = "dev-keypair"
      root_volume   = { type = "gp3", size = 20 }
      environment   = "development"
      owner         = var.owner
    }
    api-test-01 = {
      ami_id        = var.ami_id
      instance_type = "t3.small"
      key_name      = "test-keypair"
      root_volume   = { type = "gp2", size = 25 }
      environment   = "testing"
      owner         = var.owner
    }
    batch-prod-01 = {
      ami_id        = var.ami_id
      instance_type = "t8i.micro"
      key_name      = "prod-keypair"
      root_volume   = { type = "gp2", size = 50, iops = 2500 }
      environment   = "production"
      owner         = var.owner
      protect       = true
    }
    monitoring-01 = {
      ami_id        = var.ami_id
      instance_type = "t8i.small"
      key_name      = "ops-keypair"
      root_volume   = { type = "gp3", size = 40, throughput = 125 }
      environment   = "operations"
      owner         = var.owner
    }
    data-worker-01 = {
      ami_id        = var.ami_id
      instance_type = "c7i-flex.large"
      key_name      = "data-keypair"
      root_volume   = { type = "gp2", size = 30 }
      environment   = "production"
      owner         = var.owner
    }
  }
}

output "instance_ids" {
  value = module.ec2_fleet.instance_ids
}
output "private_ips" {
  value = module.ec2_fleet.private_ips
}
