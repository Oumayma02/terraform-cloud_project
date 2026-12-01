output "alb_url" {
  description = "URL of the application (Application Load Balancer)."
  value       = "http://${module.load_balancer.alb_dns_name}"
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer."
  value       = module.load_balancer.alb_dns_name
}

output "target_group_arn" {
  description = "ARN of the application target group."
  value       = module.load_balancer.target_group_arn
}

output "autoscaling_group_name" {
  description = "Name of the Auto Scaling Group."
  value       = module.compute.autoscaling_group_name
}

output "vpc_id" {
  description = "VPC ID."
  value       = module.network.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs."
  value       = module.network.public_subnet_ids
}

output "app_subnet_ids" {
  description = "Private application subnet IDs."
  value       = module.network.app_subnet_ids
}

output "database_subnet_ids" {
  description = "Private database subnet IDs."
  value       = module.network.database_subnet_ids
}

output "db_instance_id" {
  description = "RDS instance identifier."
  value       = module.database.db_instance_id
}

output "db_endpoint" {
  description = "RDS endpoint (private, reachable only from the app security group)."
  value       = module.database.db_endpoint
}

output "app_bucket_name" {
  description = "Application S3 bucket name."
  value       = module.storage.bucket_id
}
