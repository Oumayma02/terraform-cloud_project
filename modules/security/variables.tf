variable "project_name" {
  description = "Project name used as naming prefix."
  type        = string
}

variable "environment" {
  description = "Environment name."
  type        = string
}

variable "vpc_id" {
  description = "VPC where the security groups are created."
  type        = string
}

variable "app_port" {
  description = "Port the application listens on."
  type        = number
  default     = 80

  validation {
    condition     = var.app_port > 0 && var.app_port < 65536
    error_message = "app_port must be between 1 and 65535."
  }
}

variable "db_port" {
  description = "Port the database listens on."
  type        = number
  default     = 3306

  validation {
    condition     = var.db_port > 0 && var.db_port < 65536
    error_message = "db_port must be between 1 and 65535."
  }
}

variable "create_instance_role" {
  description = "Create a least-privilege IAM role + instance profile for the app instances. Set false on AWS Academy (IAM creation is blocked) and reuse an existing profile."
  type        = bool
  default     = false
}

variable "existing_instance_profile_name" {
  description = "Existing instance profile to use when create_instance_role is false (AWS Academy: LabInstanceProfile)."
  type        = string
  default     = "LabInstanceProfile"
}

variable "app_bucket_arn" {
  description = "ARN of the application bucket the instances may read/write (only used when create_instance_role is true)."
  type        = string
  default     = ""
}

variable "tags" {
  description = "Extra tags merged into the common tags."
  type        = map(string)
  default     = {}
}
