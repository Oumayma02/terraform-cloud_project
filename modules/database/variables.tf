variable "project_name" {
  description = "Project name used as naming prefix."
  type        = string
}

variable "environment" {
  description = "Environment name."
  type        = string
}

variable "database_subnet_ids" {
  description = "Private database subnets (one per AZ)."
  type        = list(string)

  validation {
    condition     = length(var.database_subnet_ids) >= 2
    error_message = "An RDS subnet group needs subnets in at least two AZs."
  }
}

variable "database_security_group_id" {
  description = "Security group attached to the database."
  type        = string
}

variable "db_instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t3.micro"

  validation {
    condition     = startswith(var.db_instance_class, "db.")
    error_message = "db_instance_class must start with db. (e.g. db.t3.micro)."
  }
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
  description = "Database administrator password. Never commit it: pass it with TF_VAR_db_password."
  type        = string
  sensitive   = true

  validation {
    condition     = length(var.db_password) >= 12 && can(regex("^[^/@\" ]+$", var.db_password))
    error_message = "db_password must be at least 12 characters and must not contain '/', '@', '\"' or spaces."
  }
}

variable "allocated_storage" {
  description = "Allocated storage in GB."
  type        = number
  default     = 20

  validation {
    condition     = var.allocated_storage >= 20
    error_message = "allocated_storage must be at least 20 GB."
  }
}

variable "multi_az" {
  description = "Deploy a standby replica in a second AZ (doubles the RDS cost)."
  type        = bool
  default     = false
}

variable "backup_retention_period" {
  description = "Days to keep automated backups."
  type        = number
  default     = 1
}

variable "deletion_protection" {
  description = "Enable RDS deletion protection (blocks terraform destroy)."
  type        = bool
  default     = false
}

variable "skip_final_snapshot" {
  description = "Skip the final snapshot on destroy."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Extra tags merged into the common tags."
  type        = map(string)
  default     = {}
}
