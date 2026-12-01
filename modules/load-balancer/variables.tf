variable "project_name" {
  description = "Project name used as naming prefix."
  type        = string
}

variable "environment" {
  description = "Environment name."
  type        = string
}

variable "vpc_id" {
  description = "VPC where the target group is created."
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnets (one per AZ) for the load balancer."
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_ids) >= 2
    error_message = "An ALB needs at least two public subnets in different AZs."
  }
}

variable "alb_security_group_id" {
  description = "Security group attached to the load balancer."
  type        = string
}

variable "app_port" {
  description = "Port the application instances listen on."
  type        = number
  default     = 80
}

variable "health_check_path" {
  description = "HTTP path used by the target group health check."
  type        = string
  default     = "/"
}

variable "certificate_arn" {
  description = "Optional ACM certificate ARN. When set, an HTTPS listener is created and HTTP is redirected to HTTPS."
  type        = string
  default     = null
}

variable "tags" {
  description = "Extra tags merged into the common tags."
  type        = map(string)
  default     = {}
}
