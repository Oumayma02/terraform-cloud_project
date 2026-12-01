variable "aws_region" {
  description = "AWS region where the environment is deployed."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project name used as naming prefix (lowercase, max 20 chars)."
  type        = string
  default     = "terraform-cloud5"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,19}$", var.project_name))
    error_message = "project_name must be 2-20 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "environment" {
  description = "Environment name."
  type        = string
  default     = "test"

  validation {
    condition     = contains(["dev", "test", "prod"], var.environment)
    error_message = "environment must be dev, test or prod."
  }
}

variable "owner" {
  description = "Owner tag (person or team responsible for the resources)."
  type        = string
  default     = "oumayma"
}

variable "vpc_cidr" {
  description = "CIDR block of the VPC."
  type        = string
  default     = "10.30.0.0/16"

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "vpc_cidr must be a valid CIDR block."
  }
}

variable "instance_type" {
  description = "EC2 instance type of the application servers."
  type        = string
  default     = "t3.micro"
}

variable "min_size" {
  description = "Minimum number of application instances."
  type        = number
  default     = 2
}

variable "desired_capacity" {
  description = "Initial desired number of application instances."
  type        = number
  default     = 2
}

variable "max_size" {
  description = "Maximum number of application instances."
  type        = number
  default     = 4
}

variable "db_instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t3.micro"
}

variable "db_multi_az" {
  description = "Enable RDS Multi-AZ (standby replica)."
  type        = bool
  default     = false
}

variable "db_name" {
  description = "Initial database name."
  type        = string
  default     = "cloudapp"
}

variable "db_username" {
  description = "Database administrator username."
  type        = string
  default     = "dbadmin"
}

variable "db_password" {
  description = "Database administrator password. Provide it with TF_VAR_db_password, never in a file."
  type        = string
  sensitive   = true
}

variable "create_instance_role" {
  description = "Create a dedicated least-privilege IAM role. Keep false on AWS Academy."
  type        = bool
  default     = false
}

variable "existing_instance_profile_name" {
  description = "Existing instance profile used when create_instance_role is false."
  type        = string
  default     = "LabInstanceProfile"
}

variable "certificate_arn" {
  description = "Optional ACM certificate ARN to enable HTTPS on the load balancer."
  type        = string
  default     = null
}

variable "create_app_bucket" {
  description = "true: Terraform creates the app S3 bucket. false (AWS Academy): create it first with the AWS CLI, see docs/troubleshooting.md."
  type        = bool
  default     = true
}
