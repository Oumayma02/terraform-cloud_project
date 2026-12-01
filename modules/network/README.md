# Module `network`

VPC across two Availability Zones with 2 public, 2 private app and 2 private database subnets, an Internet Gateway, route tables and a free S3 gateway endpoint (private egress without NAT).

Subnet CIDRs are derived with `cidrsubnet(vpc_cidr, 8, n)`: n=1,2 public, 11,12 app, 21,22 database.

## Usage

```hcl
module "network" {
  source             = "../../modules/network"
  project_name       = "terraform-cloud5"
  environment        = "dev"
  vpc_cidr           = "10.20.0.0/16"
  availability_zones = ["us-east-1a", "us-east-1b"]
}
```

## Inputs

| Name | Description | Type | Default |
|---|---|---|---|
| `project_name` | Project name used as naming prefix. | `string` | **required** |
| `environment` | Environment name (dev, test or prod). | `string` | **required** |
| `vpc_cidr` | CIDR block of the VPC (must be at least a /16 so /24 subnets can be derived). | `string` | **required** |
| `availability_zones` | Exactly two Availability Zones to spread the subnets over. | `list(string)` | **required** |
| `tags` | Extra tags merged into the common tags. | `map(string)` | `{}` |

## Outputs

| Name | Description |
|---|---|
| `vpc_id` | ID of the VPC. |
| `vpc_cidr` | CIDR block of the VPC. |
| `public_subnet_ids` | IDs of the public subnets (ALB). |
| `app_subnet_ids` | IDs of the private application subnets. |
| `database_subnet_ids` | IDs of the private database subnets. |
| `s3_endpoint_id` | ID of the S3 gateway endpoint used for private egress. |
