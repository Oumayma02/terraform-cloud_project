# Cost estimate (us-east-1, on-demand, approximate)

> Orders of magnitude computed from public list prices (2025-2026). Verify with the
> [AWS Pricing Calculator](https://calculator.aws/) and your Cost Explorer before relying on them.

## Billable resources (and what is free)

| Resource | Billed? | dev / test (per hour) | prod (per hour) |
|---|---|---|---|
| Application Load Balancer | yes (hourly + LCU) | ~0.0225 + LCU (~0.008) | same |
| 2 x EC2 `t3.micro` (prod: `t3.small` x2) | yes | ~0.0208 | ~0.0416 |
| EBS 8 GB gp3 x2 | yes | ~0.002 | ~0.002 |
| RDS `db.t3.micro` MySQL, 20 GB gp3 | yes | ~0.017 + 0.003 | ~0.034 + 0.006 (Multi-AZ x2) |
| Public IPv4 addresses of the ALB (2) | yes | ~0.010 | ~0.010 |
| S3 buckets (app + state) | tiny | ~0 | ~0 |
| S3 gateway endpoint | **free** | 0 | 0 |
| VPC, subnets, IGW, route tables, security groups | **free** | 0 | 0 |
| NAT Gateway | **not created** (would be ~0.045/h + data) | 0 | 0 |
| **Total (approx.)** | | **~0.08 USD/h = ~2 USD/day = ~60 USD/month** | **~0.12 USD/h = ~3 USD/day = ~90 USD/month** |

## How to keep the bill near zero

1. Deploy **dev** only until the code works; deploy test/prod only for the demonstration.
2. Run `scripts/destroy.sh <env>` as soon as screenshots and tests are done.
3. After destroy, check the console for leftovers: EC2, ALB, RDS (and its snapshots), EBS volumes, S3 buckets.
4. Create an AWS Budget alert (e.g. 5 USD) - free.
5. On AWS Academy the lab credit is limited: a forgotten environment burns it quickly.

## Cost-bearing resources identified in the code

`aws_lb` (ALB), `aws_autoscaling_group` (EC2 + EBS), `aws_db_instance` (RDS, Multi-AZ doubles it),
`aws_s3_bucket` (negligible). Everything else in the project is free of charge.
