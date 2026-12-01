data "aws_region" "current" {}

locals {
  name_prefix = "${var.project_name}-${var.environment}"
  tags        = merge({ Project = var.project_name, Environment = var.environment, ManagedBy = "Terraform" }, var.tags)

  # netnum 1,2 -> public | 11,12 -> private app | 21,22 -> private database
  public_subnets = {
    public_a = { cidr = cidrsubnet(var.vpc_cidr, 8, 1), az = var.availability_zones[0] }
    public_b = { cidr = cidrsubnet(var.vpc_cidr, 8, 2), az = var.availability_zones[1] }
  }
  app_subnets = {
    app_a = { cidr = cidrsubnet(var.vpc_cidr, 8, 11), az = var.availability_zones[0] }
    app_b = { cidr = cidrsubnet(var.vpc_cidr, 8, 12), az = var.availability_zones[1] }
  }
  database_subnets = {
    db_a = { cidr = cidrsubnet(var.vpc_cidr, 8, 21), az = var.availability_zones[0] }
    db_b = { cidr = cidrsubnet(var.vpc_cidr, 8, 22), az = var.availability_zones[1] }
  }
}

resource "aws_vpc" "main" {
  cidr_block           = var.vpc_cidr
  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = merge(local.tags, { Name = "${local.name_prefix}-vpc" })
}

resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = merge(local.tags, { Name = "${local.name_prefix}-igw" })
}

# ---------- Subnets ----------
resource "aws_subnet" "public" {
  for_each = local.public_subnets

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = true

  tags = merge(local.tags, { Name = "${local.name_prefix}-${each.key}", Tier = "public" })
}

resource "aws_subnet" "app" {
  for_each = local.app_subnets

  vpc_id            = aws_vpc.main.id
  cidr_block        = each.value.cidr
  availability_zone = each.value.az

  tags = merge(local.tags, { Name = "${local.name_prefix}-${each.key}", Tier = "private-app" })
}

resource "aws_subnet" "database" {
  for_each = local.database_subnets

  vpc_id            = aws_vpc.main.id
  cidr_block        = each.value.cidr
  availability_zone = each.value.az

  tags = merge(local.tags, { Name = "${local.name_prefix}-${each.key}", Tier = "private-database" })
}

# ---------- Public routing (Internet Gateway) ----------
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = merge(local.tags, { Name = "${local.name_prefix}-public-rt" })
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.main.id
}

resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

# ---------- Private app routing ----------
# Controlled egress strategy: NO NAT Gateway (saves ~32 USD/month).
# Instances reach the Amazon Linux repositories (hosted on S3) through a free
# S3 Gateway VPC endpoint. They have no route to the Internet at all.
resource "aws_route_table" "private_app" {
  vpc_id = aws_vpc.main.id

  tags = merge(local.tags, { Name = "${local.name_prefix}-private-app-rt" })
}

resource "aws_route_table_association" "private_app" {
  for_each = aws_subnet.app

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private_app.id
}

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.${data.aws_region.current.name}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = [aws_route_table.private_app.id]

  tags = merge(local.tags, { Name = "${local.name_prefix}-s3-endpoint" })
}

# ---------- Private database routing (no route out) ----------
resource "aws_route_table" "private_database" {
  vpc_id = aws_vpc.main.id

  tags = merge(local.tags, { Name = "${local.name_prefix}-private-db-rt" })
}

resource "aws_route_table_association" "private_database" {
  for_each = aws_subnet.database

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private_database.id
}
