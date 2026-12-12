locals {
  protected_instances = { for name, cfg in var.instances : name => cfg if cfg.protect }
  standard_instances  = { for name, cfg in var.instances : name => cfg if !cfg.protect }
}

resource "aws_instance" "protected" {
  for_each                = local.protected_instances
  ami                     = each.value.ami_id
  instance_type           = each.value.instance_type
  key_name                = each.value.key_name
  subnet_id               = var.subnet_id
  vpc_security_group_ids  = var.vpc_security_group_ids
  disable_api_termination = true

  root_block_device {
    volume_type = each.value.root_volume.type
    volume_size = each.value.root_volume.size
    encrypted   = each.value.root_volume.encrypted
    iops        = contains(["io1", "io2"], each.value.root_volume.type) ? each.value.root_volume.iops : null
    throughput  = each.value.root_volume.type == "gp3" ? each.value.root_volume.throughput : null
  }

  tags = merge(var.common_tags, {
    Name        = each.key
    Environment = each.value.environment
    Owner       = each.value.owner
  })

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_instance" "standard" {
  for_each               = local.standard_instances
  ami                    = each.value.ami_id
  instance_type          = each.value.instance_type
  key_name               = each.value.key_name
  subnet_id              = var.subnet_id
  vpc_security_group_ids = var.vpc_security_group_ids

  root_block_device {
    volume_type = each.value.root_volume.type
    volume_size = each.value.root_volume.size
    encrypted   = each.value.root_volume.encrypted
    throughput  = each.value.root_volume.type == "gp3" ? each.value.root_volume.throughput : null
  }

  tags = merge(var.common_tags, {
    Name        = each.key
    Environment = each.value.environment
    Owner       = each.value.owner
  })
}
