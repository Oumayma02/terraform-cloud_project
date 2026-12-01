# Security choices

| Requirement (project sheet) | Implementation | Where |
|---|---|---|
| ALB accepts HTTP/HTTPS from Internet | SG `alb`: 80 and 443 from 0.0.0.0/0; HTTPS listener when `certificate_arn` is set | `modules/security`, `modules/load-balancer` |
| App accepts web traffic only from the ALB SG | SG `app` ingress references SG `alb` (no CIDR) | `modules/security` |
| DB accepts connections only from the app SG | SG `db` ingress references SG `app`; no egress rule; `publicly_accessible = false` | `modules/security`, `modules/database` |
| No password/secret in Git | `db_password` is `sensitive`, no default, injected through `TF_VAR_db_password` / GitHub secret; `*.tfvars`, `*.tfstate`, `*.tfplan` are git-ignored | `.gitignore`, `environments/*/variables.tf` |
| Limited, justified admin access | **No SSH, no key pair, no public IP**; instances are private. Operations go through Terraform and the ASG | `modules/compute` |
| S3 blocks public access | `aws_s3_bucket_public_access_block` (4 flags) + ownership controls + TLS-only policy | `modules/storage`, `bootstrap` |
| Encryption of sensitive data and state | S3 AES256 (app + state), EBS encrypted, RDS `storage_encrypted`, `encrypt = true` in the backend | all |
| Least-privilege IAM | optional role limited to `s3:GetObject/PutObject` on the app bucket and `s3:ListBucket`; on AWS Academy the pre-created `LabInstanceProfile` is reused because IAM creation is blocked | `modules/security` |

## Additional hardening

- IMDSv2 required (`http_tokens = "required"`, hop limit 1) - protects against SSRF credential theft.
- ALB drops invalid HTTP headers.
- App SG egress limited to 443 (repos through the S3 endpoint) and the DB port; ALB egress limited to the app port.
- Versioning on the state bucket allows rollback of a corrupted state; lockfile prevents concurrent applies.
- Variable validations reject weak DB passwords, bad CIDRs, wrong environments and invalid capacities before any API call.

## CI/CD secrets

- Preferred: GitHub OIDC -> IAM role (no stored key). Fallback for AWS Academy: encrypted GitHub secrets (temporary keys).
- Secrets are exposed to steps as environment variables, which GitHub masks in logs.
- The binary plan (which may contain sensitive values) is kept 1 day; only the readable `plan.txt` is kept 14 days.
- `apply`/`destroy` run only from `main` and after a human approval on the GitHub Environment.

## Residual risks (to mention in the defense)

- HTTP traffic is not encrypted until an ACM certificate (needs a domain) is supplied.
- The ALB security group is open to the whole Internet by design (public web app).
- On AWS Academy the shared `LabInstanceProfile` is broader than least-privilege.
- State contains the DB password in clear (as for any Terraform-managed secret): hence encryption + restricted bucket access.
