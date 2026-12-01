output "alb_security_group_id" {
  description = "ALB security group ID."
  value       = aws_security_group.alb.id
}

output "app_security_group_id" {
  description = "Application security group ID."
  value       = aws_security_group.app.id
}

output "database_security_group_id" {
  description = "Database security group ID."
  value       = aws_security_group.database.id
}

output "instance_profile_name" {
  description = "Instance profile attached to the app instances (created or existing)."
  value       = var.create_instance_role ? aws_iam_instance_profile.app[0].name : var.existing_instance_profile_name
}
