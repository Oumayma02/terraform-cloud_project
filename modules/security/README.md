# Module `security`

Security groups for ALB / application / database (chained, least privilege) and an optional least-privilege IAM role + instance profile.

`create_instance_role = false` (default) reuses an existing profile such as AWS Academy's `LabInstanceProfile`.

## Usage

```hcl
module "security" {
  source       = "../../modules/security"
  project_name = "terraform-cloud5"
  environment  = "dev"
  vpc_id       = module.network.vpc_id
}
```

## Inputs

| Name | Description | Type | Default |
|---|---|---|---|
| `project_name` | Project name used as naming prefix. | `string` | **required** |
| `environment` | Environment name. | `string` | **required** |
| `vpc_id` | VPC where the security groups are created. | `string` | **required** |
| `app_port` | Port the application listens on. | `number` | `80` |
| `db_port` | Port the database listens on. | `number` | `3306` |
| `create_instance_role` | Create a least-privilege IAM role + instance profile for the app instances. Set false on AWS Academy (IAM creation is blocked) and reuse an existing profile. | `bool` | `False` |
| `existing_instance_profile_name` | Existing instance profile to use when create_instance_role is false (AWS Academy: LabInstanceProfile). | `string` | `LabInstanceProfile` |
| `app_bucket_arn` | ARN of the application bucket the instances may read/write (only used when create_instance_role is true). | `string` | `` |
| `tags` | Extra tags merged into the common tags. | `map(string)` | `{}` |

## Outputs

| Name | Description |
|---|---|
| `alb_security_group_id` | ALB security group ID. |
| `app_security_group_id` | Application security group ID. |
| `database_security_group_id` | Database security group ID. |
| `instance_profile_name` | Instance profile attached to the app instances (created or existing). |
