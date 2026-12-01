# Module `storage`

Private S3 bucket: versioning, AES256 encryption, public access fully blocked, TLS-only policy and lifecycle rules.

`force_destroy = true` by default so `terraform destroy` works in the lab.

## Usage

```hcl
module "storage" {
  source       = "../../modules/storage"
  project_name = "terraform-cloud5"
  environment  = "dev"
}
```

## Inputs

| Name | Description | Type | Default |
|---|---|---|---|
| `project_name` | Project name used as naming prefix. | `string` | **required** |
| `environment` | Environment name. | `string` | **required** |
| `noncurrent_version_expiration_days` | Days after which old (noncurrent) object versions are deleted. | `number` | `30` |
| `force_destroy` | Allow terraform destroy to delete the bucket even if it contains objects. | `bool` | `True` |
| `tags` | Extra tags merged into the common tags. | `map(string)` | `{}` |

## Outputs

| Name | Description |
|---|---|
| `bucket_id` | Name of the application S3 bucket. |
| `bucket_arn` | ARN of the application S3 bucket. |
