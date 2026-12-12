variable "instances" {
  description = "Five EC2 definitions keyed by logical instance name."
  type = map(object({
    ami_id        = string
    instance_type = string
    key_name      = string
    root_volume = object({
      type       = string
      size       = number
      iops       = optional(number)
      throughput = optional(number)
      encrypted  = optional(bool, true)
    })
    environment = string
    owner       = string
    protect     = optional(bool, false)
  }))

  validation {
    condition     = length(var.instances) == 5
    error_message = "Exactly five instance definitions are required."
  }

  validation {
    condition     = length([for x in values(var.instances) : x if x.protect]) == 1
    error_message = "Exactly one instance must set protect = true."
  }

  validation {
    condition = alltrue([
      for x in values(var.instances) :
      contains(["gp2", "gp3", "io1", "io2", "st1", "sc1", "standard"], x.root_volume.type)
    ])
    error_message = "Unsupported root EBS volume type."
  }

  validation {
    condition = alltrue([
      for x in values(var.instances) :
      contains(["io1", "io2"], x.root_volume.type) ? try(x.root_volume.iops, 0) > 0 : true
    ])
    error_message = "io1/io2 volumes require a positive IOPS value."
  }
}
variable "common_tags" {
  description = "Additional tags applied to every instance."
  type        = map(string)
  default     = {}
}

variable "subnet_id" {
  description = "ID of the VPC subnet in which to launch every instance."
  type        = string
}

variable "vpc_security_group_ids" {
  description = "Security group IDs from the VPC containing subnet_id."
  type        = set(string)

  validation {
    condition     = length(var.vpc_security_group_ids) > 0
    error_message = "At least one VPC security group ID must be provided."
  }
}
