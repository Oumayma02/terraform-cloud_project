# Mandatory tests - results

Fill the *Result* and *Evidence* columns while you run each test (replace the TODOs). Automated helpers: `scripts/test-all.sh`, `scripts/failover-test.sh`, `scripts/scale-test.sh`.

Environment tested: `dev`  -  Date: TODO  -  Tester: TODO

| # | Test | Procedure | Expected | Result | Evidence |
|---|---|---|---|---|---|
| 1 | Format | `terraform fmt -check -recursive` | no difference | TODO | `evidence/01-fmt.png` |
| 2 | Validation | `terraform validate` | Success | TODO | `evidence/02-validate.png` |
| 3 | Plan | `terraform plan` | plan without error | TODO | `evidence/03-plan.png` |
| 4 | Web access | open `terraform output alb_url` | page displayed | TODO | `evidence/04-web.png` |
| 5 | Load distribution | refresh 10+ times (or `test-all.sh`) | several hosts/AZs seen | TODO | `evidence/05-distribution.png` |
| 6 | Failure | `scripts/failover-test.sh dev` (stops 1 instance) | service still available, ASG replaces the instance | TODO | `evidence/06-failover.png` |
| 7 | Auto Scaling | `scripts/scale-test.sh dev 3` | instance count follows desired capacity | TODO | `evidence/07-scaling.png` |
| 8 | DB security | `test-all.sh` step 6 / try to reach the endpoint from your PC | access refused, `PubliclyAccessible = False` | TODO | `evidence/08-db.png` |
| 9 | Destruction | `scripts/destroy.sh dev` | all resources deleted | TODO | `evidence/09-destroy.png` |

## Extra checks

| Check | How | Result |
|---|---|---|
| Target group Healthy | EC2 -> Target Groups -> *Targets* | TODO |
| No state in Git | `git ls-files \| grep -E "tfstate\|\.terraform/"` returns nothing | TODO |
| No secret in Git | `git log -p \| grep -i -E "password\|secret\|AKIA"` shows no real value | TODO |
| State encrypted + versioned | S3 -> state bucket -> Properties | TODO |
| Pipeline green | Actions tab | TODO |

## Screenshots to capture (project sheet, section 26)

Save them in `docs/evidence/` using the file names above.

1. Pipeline with fmt, validate and plan successful
2. VPC and subnets (VPC console -> *Your VPCs* / *Subnets*)
3. Load Balancer and healthy Target Group
4. Auto Scaling Group and its instances (2 AZs)
5. RDS in the private subnets (Connectivity: *Publicly accessible = No*)
6. Remote backend (S3 bucket with `dev/terraform.tfstate`)
7. Web page reachable through the ALB (showing the host)
8. Failure test result (terminal output + instance stopped)
