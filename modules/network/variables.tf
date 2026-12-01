variable "project_name" {
  description = "Project name used as naming prefix."
  type        = string
}

variable "environment" {
  description = "Environment name (dev, test or prod)."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC (must be at least a /16 so /24 subnets can be derived)."
  type        = string

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0)) && tonumber(split("/", var.vpc_cidr)[1]) <= 16
    error_message = "vpc_cidr must be a valid CIDR block with a prefix of /16 or larger (e.g. 10.20.0.0/16)."
  }
}

variable "availability_zones" {
  description = "Exactly two Availability Zones to spread the subnets over."
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) == 2
    error_message = "Exactly two availability zones are required."
  }
}

variable "tags" {
  description = "Extra tags merged into the common tags."
  type        = map(string)
  default     = {}
}
