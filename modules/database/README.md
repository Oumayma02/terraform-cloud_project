# Module `database`

Private RDS MySQL 8.0: subnet group, parameter group (utf8mb4), encrypted storage, `publicly_accessible = false`, optional Multi-AZ.

The password is a sensitive variable with validation; pass it with `TF_VAR_db_password`.

## Usage

```hcl
module "database" {
  source                     = "../../modules/database"
  project_name               = "terraform-cloud5"
  environment                = "dev"
  database_subnet_ids        = module.network.database_subnet_ids
  database_security_group_id = module.security.database_security_group_id
  db_password                = var.db_password # from TF_VAR_db_password
}
```

## Inputs

| Name | Description | Type | Default |
|---|---|---|---|
| `project_name` | Project name used as naming prefix. | `string` | **required** |
| `environment` | Environment name. | `string` | **required** |
| `database_subnet_ids` | Private database subnets (one per AZ). | `list(string)` | **required** |
| `database_security_group_id` | Security group attached to the database. | `string` | **required** |
| `db_instance_class` | RDS instance class. | `string` | `db.t3.micro` |
| `db_name` | Initial database name. | `string` | `cloudapp` |
| `db_username` | Database administrator username. | `string` | `dbadmin` |
| `db_password` | Database administrator password. Never commit it: pass it with TF_VAR_db_password. | `string` | **required** |
| `allocated_storage` | Allocated storage in GB. | `number` | `20` |
| `multi_az` | Deploy a standby replica in a second AZ (doubles the RDS cost). | `bool` | `False` |
| `backup_retention_period` | Days to keep automated backups. | `number` | `1` |
| `deletion_protection` | Enable RDS deletion protection (blocks terraform destroy). | `bool` | `False` |
| `skip_final_snapshot` | Skip the final snapshot on destroy. | `bool` | `True` |
| `tags` | Extra tags merged into the common tags. | `map(string)` | `{}` |

## Outputs

| Name | Description |
|---|---|
| `db_instance_id` | RDS instance identifier. |
| `db_endpoint` | RDS endpoint (host:port). |
| `db_address` | RDS hostname. |
| `db_port` | RDS port. |
| `db_name` | Initial database name. |
