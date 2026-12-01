variable "project_name" {
  description = "Project name used as naming prefix."
  type        = string
}

variable "environment" {
  description = "Environment name."
  type        = string
}

variable "noncurrent_version_expiration_days" {
  description = "Days after which old (noncurrent) object versions are deleted."
  type        = number
  default     = 30

  validation {
    condition     = var.noncurrent_version_expiration_days >= 1
    error_message = "noncurrent_version_expiration_days must be at least 1."
  }
}

variable "force_destroy" {
  description = "Allow terraform destroy to delete the bucket even if it contains objects."
  type        = bool
  default     = true
}

variable "create_bucket" {
  description = "true: Terraform creates the bucket. false: the bucket already exists (created with the AWS CLI, AWS Academy) and Terraform only configures it."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Extra tags merged into the common tags."
  type        = map(string)
  default     = {}
}
