# Module `load-balancer`

Internet-facing Application Load Balancer, target group with health checks and listeners (HTTP forward, or HTTP->HTTPS redirect when `certificate_arn` is set).

The target group health check must report *Healthy* before the ALB serves traffic.

## Usage

```hcl
module "load_balancer" {
  source                = "../../modules/load-balancer"
  project_name          = "terraform-cloud5"
  environment           = "dev"
  vpc_id                = module.network.vpc_id
  public_subnet_ids     = module.network.public_subnet_ids
  alb_security_group_id = module.security.alb_security_group_id
}
```

## Inputs

| Name | Description | Type | Default |
|---|---|---|---|
| `project_name` | Project name used as naming prefix. | `string` | **required** |
| `environment` | Environment name. | `string` | **required** |
| `vpc_id` | VPC where the target group is created. | `string` | **required** |
| `public_subnet_ids` | Public subnets (one per AZ) for the load balancer. | `list(string)` | **required** |
| `alb_security_group_id` | Security group attached to the load balancer. | `string` | **required** |
| `app_port` | Port the application instances listen on. | `number` | `80` |
| `health_check_path` | HTTP path used by the target group health check. | `string` | `/` |
| `certificate_arn` | Optional ACM certificate ARN. When set, an HTTPS listener is created and HTTP is redirected to HTTPS. | `string` | `null` |
| `tags` | Extra tags merged into the common tags. | `map(string)` | `{}` |

## Outputs

| Name | Description |
|---|---|
| `alb_arn` | ARN of the Application Load Balancer. |
| `alb_dns_name` | DNS name of the Application Load Balancer. |
| `alb_zone_id` | Route 53 zone ID of the load balancer. |
| `target_group_arn` | ARN of the application target group. |
