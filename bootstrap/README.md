# Bootstrap - remote state bucket

Creates the S3 bucket used by `environments/*/backend.tf` (versioning, AES256 encryption,
public access blocked, TLS-only policy). State locking uses S3 native lockfiles
(`use_lockfile = true`, Terraform >= 1.10), so no DynamoDB table is needed.

## AWS Academy / restricted accounts: use the script

A service control policy denies `s3:GetBucketObjectLockConfiguration`, which the Terraform AWS provider
calls on every bucket it manages. `terraform apply` here then fails with
"explicit deny in a service control policy". Create the bucket with the AWS CLI instead:

```bash
bash scripts/bootstrap.sh            # from the repository root, in Git Bash / Linux / macOS
```

It is idempotent and produces the same bucket as the Terraform code below.

## Regular AWS account: Terraform

```bash
cd bootstrap
terraform init
terraform apply
```

The bucket name is global: change `state_bucket_name` here **and** in the three `backend.tf` files
(and in `scripts/bootstrap.sh`) if it is already taken.

If this folder holds a failed local state from an earlier attempt, delete `terraform.tfstate*` and
`.terraform/` here before switching to the script, so Terraform does not try to manage the bucket.

Never destroy this bucket while an environment still exists.
