# Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `ExpiredToken`, `InvalidClientTokenId`, `no valid credential sources` | AWS Academy session ended | restart the lab, paste the new keys in `~/.aws/credentials`, update the 3 GitHub secrets |
| `Error acquiring the state lock` | previous run killed | wait, or `terraform force-unlock <ID>` (only if nobody else is running) |
| bootstrap: `GetObjectLockConfiguration ... explicit deny in a service control policy` | AWS Academy blocks a read call the provider makes on every bucket | do not use `terraform apply` in `bootstrap/`; run `bash scripts/bootstrap.sh` (AWS CLI) and delete `bootstrap/terraform.tfstate*` |
| `BucketAlreadyExists` (bootstrap) | bucket names are global | change `state_bucket_name` in `bootstrap/main.tf` **and** the 3 `backend.tf` |
| `Backend initialization required` / bucket not found | bootstrap not applied | run `bootstrap` first |
| `Unsupported argument use_lockfile` | Terraform < 1.10 | upgrade Terraform |
| `db_password ... must be at least 12 characters` | weak or forbidden characters | use 12+ chars without `/ @ " ` or space |
| `No value for required variable db_password` | `TF_VAR_db_password` not exported in this terminal | export it again |
| `reading S3 Bucket ... object lock configuration ... explicit deny in a service control policy` | AWS Academy blocks a read call the provider makes on every bucket it manages | create the bucket with the AWS CLI, set `create_app_bucket = false` (see below) |
| `AccessDenied` creating IAM role/profile | AWS Academy blocks IAM | keep `create_instance_role = false` |
| `InvalidParameterCombination ... instance class` / `Unsupported instance type` | Academy allowlist | use `t3.micro/small/medium`, `db.t3.micro/small/medium` |
| `VpcLimitExceeded` | 5 VPCs per region | destroy unused environments / old VPCs |
| `AddressLimitExceeded` / quota errors | account quotas | clean unused resources |
| Targets stay *Unhealthy* | instance still booting (3-5 min) or `dnf install` failed | wait; check EC2 -> instance -> *Monitor and troubleshoot -> Get system log* (cloud-init output); verify the S3 endpoint exists and is associated with `private-app-rt` |
| ALB URL shows 503 | no healthy target yet | same as above |
| Page shows `Instance: unknown` | metadata unreachable | harmless; the hostname is still shown |
| `terraform destroy` stuck on RDS | RDS deletion takes 5-10 min | wait; check `deletion_protection` is `false` |
| `DependencyViolation` on destroy | ENIs of the ALB still releasing | re-run `terraform destroy` after a minute |
| Plan wants to replace instances after a change | `user_data` / launch template changed | expected: the ASG does a rolling instance refresh |
| Pipeline: `Credentials could not be loaded` | secrets missing/expired | see [cicd-setup.md](cicd-setup.md) |
| Pipeline `plan` job fails on PR from a fork | forks get no secrets | work on branches of the same repo |
| `.terraform` is huge / Git is slow | provider binary (~650 MB) committed | it must stay git-ignored: `git rm -r --cached environments/*/.terraform` |

## AWS Academy: S3 bucket blocked by a service control policy

```powershell
# 1. create the bucket by CLI (name = <project>-<env>-<account id>-app), then block public access
$acct = aws sts get-caller-identity --query Account --output text
$b = "terraform-cloud5-dev-$acct-app"
aws s3api create-bucket --bucket $b --region us-east-1
# 2. tell Terraform to only configure it
cd environments\dev
Set-Content terraform.tfvars 'create_app_bucket = false'   # git-ignored file
terraform plan -out=tfplan ; terraform apply tfplan
```

For GitHub Actions add the repository **variable** `CREATE_APP_BUCKET` = `false` (Settings -> Secrets and variables -> Actions -> Variables).
After `terraform destroy`, delete the bucket yourself: `aws s3 rb s3://$b --force`.
