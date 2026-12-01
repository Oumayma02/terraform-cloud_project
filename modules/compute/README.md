# Module `compute`

Launch Template (Amazon Linux 2023, IMDSv2, encrypted gp3 root volume, nginx via `user_data.sh.tftpl`), Auto Scaling Group over the private subnets and a CPU target-tracking policy.

The page shows hostname, instance ID and AZ so load balancing is visible. Instances are replaced automatically when the launch template changes (instance refresh).

## Usage

```hcl
module "compute" {
  source                    = "../../modules/compute"
  project_name              = "terraform-cloud5"
  environment               = "dev"
  private_subnet_ids        = module.network.app_subnet_ids
  app_security_group_id     = module.security.app_security_group_id
  target_group_arn          = module.load_balancer.target_group_arn
  iam_instance_profile_name = module.security.instance_profile_name
}
```

## Inputs

| Name | Description | Type | Default |
|---|---|---|---|
| `project_name` | Project name used as naming prefix. | `string` | **required** |
| `environment` | Environment name. | `string` | **required** |
| `private_subnet_ids` | Private application subnets (one per AZ) used by the Auto Scaling Group. | `list(string)` | **required** |
| `app_security_group_id` | Security group attached to the instances. | `string` | **required** |
| `target_group_arn` | ALB target group the instances register to. | `string` | **required** |
| `iam_instance_profile_name` | Instance profile attached to the instances. | `string` | **required** |
| `instance_type` | EC2 instance type. | `string` | `t3.micro` |
| `min_size` | Minimum number of instances. | `number` | `2` |
| `max_size` | Maximum number of instances. | `number` | `4` |
| `desired_capacity` | Desired number of instances. | `number` | `2` |
| `cpu_target_percent` | Average CPU utilisation targeted by the scaling policy. | `number` | `50` |
| `tags` | Extra tags merged into the common tags. | `map(string)` | `{}` |

## Outputs

| Name | Description |
|---|---|
| `launch_template_id` | ID of the EC2 Launch Template. |
| `autoscaling_group_name` | Name of the Auto Scaling Group. |
| `autoscaling_group_arn` | ARN of the Auto Scaling Group. |
