# Terraform Cloud Project - AWS infrastructure with CI/CD

Modular, secure and reproducible AWS platform deployed with **Terraform** and validated/deployed by a
**GitHub Actions** pipeline. Three isolated environments (`dev`, `test`, `prod`) share the same six modules.

![Architecture](docs/architecture.png)

| | |
|---|---|
| Cloud / region | AWS - `us-east-1` (AWS Academy compatible) |
| Terraform | `>= 1.10` (S3 native state locking), AWS provider `~> 5.0` |
| Naming | `<project>-<environment>-<resource>` (project = `terraform-cloud5`) |
| Mandatory tags | `Project`, `Environment`, `Owner`, `ManagedBy` (provider `default_tags` + module tags) |

## 1. What gets deployed

- **VPC** across 2 Availability Zones: 2 public, 2 private-app and 2 private-database subnets, Internet Gateway.
- **Controlled egress**: no NAT Gateway; private instances reach the Amazon Linux repositories through a free **S3 gateway endpoint**.
- **Application Load Balancer** + target group (health check `/`) - HTTP, optional HTTPS via `certificate_arn`.
- **Launch Template + Auto Scaling Group** (min 2 instances, one per AZ, IMDSv2, encrypted disks) serving an nginx page that shows hostname / instance ID / AZ.
- **RDS MySQL 8.0** in private DB subnets, encrypted, not publicly accessible (Multi-AZ in prod).
- **S3 bucket**: versioning, AES256, public access blocked, TLS-only, lifecycle rule.
- **Security groups chained**: Internet -> ALB -> app -> DB (each tier only accepts the previous tier's security group).
- **Remote state** in a versioned, encrypted S3 bucket, one state file per environment.

## 2. Repository layout

```
.github/workflows/                 4 workflows: ci, deploy, destroy, security
bootstrap/                        creates the remote-state S3 bucket (run once)
modules/{network,security,load-balancer,compute,database,storage}/
environments/{dev,test,prod}/     one root module + one state per environment
scripts/                          deploy, destroy and test helpers
docs/                             architecture, security, costs, tests, CI/CD setup, report plan
```

## 3. Prerequisites

- Terraform **>= 1.10** (64-bit), AWS CLI v2, Git. On Windows run the `scripts/*.sh` from **Git Bash** (or use the plain commands below).
- An AWS account / AWS Academy Learner Lab with a running lab session.
- A GitHub repository (for the pipeline).

## 4. Authentication (no secret in Git)

**Local - AWS Academy:** start the lab, click *AWS Details -> AWS CLI -> Show*, paste the three values into `~/.aws/credentials`
(`aws_access_key_id`, `aws_secret_access_key`, `aws_session_token`). This file lives in your home directory, not in the repo.
The keys **expire when the lab stops** - refresh them each session.

```bash
aws sts get-caller-identity          # must print your account, otherwise the keys are expired
```

**Database password** - never in a file. Export it for the current terminal only (12+ characters, no `/ @ " ` or space):

```bash
export TF_VAR_db_password='ChangeMe-Strong-2026'      # Git Bash / Linux / macOS
```
```powershell
$env:TF_VAR_db_password = 'ChangeMe-Strong-2026'      # PowerShell
```

**CI/CD:** repository secrets / OIDC role - see [docs/cicd-setup.md](docs/cicd-setup.md).

## 5. Deploy

```bash
# Step 0 - once: remote state bucket (skip if terraform-state-cloud5-oumayma-2026 already exists)
bash scripts/bootstrap.sh          # AWS CLI; on AWS Academy Terraform cannot create this bucket (see bootstrap/README.md)

# Step 1 - an environment (start with dev)
cd environments/dev
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
terraform output alb_url             # open it in a browser (wait 3-5 min for Healthy targets)
```

Or in one go: `scripts/deploy.sh dev`.

## 6. Test

```bash
scripts/test-all.sh dev          # fmt, validate, plan, web access, load distribution, DB exposure
scripts/failover-test.sh dev     # stops an instance, the site must stay up
scripts/scale-test.sh dev 3      # changes the ASG capacity, then restores it
```

The mandatory test table and evidence checklist are in [docs/tests.md](docs/tests.md).

## 7. Destroy (do it right after the demo - the ALB and RDS cost money)

```bash
scripts/destroy.sh dev           # or: cd environments/dev && terraform destroy
```

Destroy order if you also created the state bucket: environments first, `bootstrap` last.

## 8. Environments

| Env | VPC CIDR | Instances | Type | RDS | Deployment |
|---|---|---|---|---|---|
| dev | 10.20.0.0/16 | 2 - 4 | t3.micro | single-AZ | manual dispatch from `main` (light validation) |
| test | 10.30.0.0/16 | 2 - 4 | t3.micro | single-AZ | manual dispatch + approval |
| prod | 10.40.0.0/16 | 2 - 6 | t3.small | Multi-AZ | manual dispatch + approval, `main` only |

Differences are passed by variables only; the modules are identical. Override defaults with a git-ignored
`terraform.tfvars` (see each `terraform.tfvars.example`).

## 9. Modules

| Module | Role |
|---|---|
| [network](modules/network) | VPC, 6 subnets, IGW, route tables, S3 gateway endpoint |
| [security](modules/security) | Security groups, optional least-privilege IAM role |
| [load-balancer](modules/load-balancer) | ALB, listeners, target group, health check |
| [compute](modules/compute) | Launch Template, user_data, ASG, CPU scaling policy |
| [database](modules/database) | RDS subnet/parameter group and instance |
| [storage](modules/storage) | S3 bucket (versioning, encryption, lifecycle, TLS-only) |

## 10. Main variables and outputs

| Variable | Default | Meaning |
|---|---|---|
| `aws_region` | `us-east-1` | region |
| `project_name` | `terraform-cloud5` | naming prefix (validated) |
| `environment` | dev / test / prod | validated |
| `vpc_cidr` | 10.20/30/40.0.0/16 | VPC range |
| `instance_type` | t3.micro (prod t3.small) | app servers |
| `min_size` / `desired_capacity` / `max_size` | 2 / 2 / 4 | ASG size (validated: min >= 2) |
| `db_instance_class` | db.t3.micro | RDS class |
| `db_password` | *none* | **sensitive**, via `TF_VAR_db_password` |
| `create_instance_role` | false | `true` outside AWS Academy |

Outputs: `alb_url`, `alb_dns_name`, `autoscaling_group_name`, `vpc_id`, subnet IDs, `db_endpoint`, `app_bucket_name`.

## 11. CI/CD

Four separate workflows in `.github/workflows/`, one job each, same goal (safe, reproducible deployment):

| Workflow | Trigger | What it does |
|---|---|---|
| `1 - CI (validate + plan)` (`ci.yml`) | every pull request | `fmt -check`, `init`, `validate`, then `plan` for dev/test/prod; the readable plan is posted as a PR comment and kept as an artifact. Never deploys. |
| `2 - Deploy (plan then apply)` (`deploy.yml`) | manual, from `main` | plan for one environment, optional `plan_only`, then apply the exact reviewed plan after approval (required reviewers on test and prod). |
| `3 - Destroy (cost control)` (`destroy.yml`) | manual, from `main` | you must retype the environment name, a destroy plan is produced, then a reviewer approves before deletion. |
| `4 - Security scan` (`security.yml`) | PR, push, weekly | Trivy (Terraform misconfigurations) and Gitleaks (secrets in history). |

Secrets come from GitHub (OIDC role or encrypted secrets), never from the repository.

Details: [docs/cicd-setup.md](docs/cicd-setup.md).

## 12. Costs and known limits

Roughly **0.08 USD/hour (~2 USD/day) per dev/test environment**, mostly ALB + RDS + 2 EC2; prod about 0.12 USD/hour. Details and
assumptions in [docs/costs.md](docs/costs.md). **Destroy when you are done.**

Known limits: HTTP only unless you provide an ACM certificate; no NAT (instances cannot reach the Internet, only S3);
no SSH/SSM access by design; single region; AWS Academy keys are temporary and its IAM restrictions prevent creating custom roles
(hence `LabInstanceProfile`).

## 13. Troubleshooting

See [docs/troubleshooting.md](docs/troubleshooting.md) (expired credentials, state lock, bucket name taken,
unhealthy targets, RDS password errors, IAM errors on AWS Academy...).

## 14. Documentation

[architecture](docs/architecture.md) - [security](docs/security.md) - [costs](docs/costs.md) - [CI/CD setup](docs/cicd-setup.md) -
[tests](docs/tests.md) - [troubleshooting](docs/troubleshooting.md) - [report & defense plan](docs/rapport-et-soutenance.md)
