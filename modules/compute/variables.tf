variable "project_name" {
  description = "Project name used as naming prefix."
  type        = string
}

variable "environment" {
  description = "Environment name."
  type        = string
}

variable "private_subnet_ids" {
  description = "Private application subnets (one per AZ) used by the Auto Scaling Group."
  type        = list(string)

  validation {
    condition     = length(var.private_subnet_ids) >= 2
    error_message = "At least two private subnets are required for high availability."
  }
}

variable "app_security_group_id" {
  description = "Security group attached to the instances."
  type        = string
}

variable "target_group_arn" {
  description = "ALB target group the instances register to."
  type        = string
}

variable "iam_instance_profile_name" {
  description = "Instance profile attached to the instances."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"

  validation {
    condition     = can(regex("^[a-z][a-z0-9]*\\.[a-z0-9]+$", var.instance_type))
    error_message = "instance_type must look like t3.micro."
  }
}

variable "min_size" {
  description = "Minimum number of instances."
  type        = number
  default     = 2

  validation {
    condition     = var.min_size >= 2
    error_message = "min_size must be at least 2 (high availability across two AZs)."
  }
}

variable "max_size" {
  description = "Maximum number of instances."
  type        = number
  default     = 4
}

variable "desired_capacity" {
  description = "Desired number of instances."
  type        = number
  default     = 2

  validation {
    condition     = var.desired_capacity >= var.min_size && var.desired_capacity <= var.max_size
    error_message = "desired_capacity must be between min_size and max_size."
  }
}

variable "cpu_target_percent" {
  description = "Average CPU utilisation targeted by the scaling policy."
  type        = number
  default     = 50

  validation {
    condition     = var.cpu_target_percent > 10 && var.cpu_target_percent < 90
    error_message = "cpu_target_percent must be between 10 and 90."
  }
}

variable "tags" {
  description = "Extra tags merged into the common tags."
  type        = map(string)
  default     = {}
}
