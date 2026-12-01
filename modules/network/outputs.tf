output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.main.id
}

output "vpc_cidr" {
  description = "CIDR block of the VPC."
  value       = aws_vpc.main.cidr_block
}

output "public_subnet_ids" {
  description = "IDs of the public subnets (ALB)."
  value       = [for s in aws_subnet.public : s.id]
}

output "app_subnet_ids" {
  description = "IDs of the private application subnets."
  value       = [for s in aws_subnet.app : s.id]
}

output "database_subnet_ids" {
  description = "IDs of the private database subnets."
  value       = [for s in aws_subnet.database : s.id]
}

output "s3_endpoint_id" {
  description = "ID of the S3 gateway endpoint used for private egress."
  value       = aws_vpc_endpoint.s3.id
}
