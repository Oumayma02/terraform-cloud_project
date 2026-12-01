# Architecture

![Architecture](architecture.png)

Editable source: [architecture.svg](architecture.svg).

## Request flow

1. A visitor opens the ALB DNS name (`terraform output alb_url`).
2. The **ALB** (public subnets A and B) forwards the request to a healthy target.
3. An **EC2 instance** in a *private* app subnet answers with its hostname, instance ID and AZ.
4. The application tier may talk to **RDS** (private DB subnets) on port 3306 only.
5. Instances download packages through the **S3 gateway endpoint**; they have no route to the Internet.

## Network plan (dev example)

| Component | CIDR | AZ |
|---|---|---|
| VPC | 10.20.0.0/16 | - |
| Public A / B | 10.20.1.0/24, 10.20.2.0/24 | 1st / 2nd |
| Private app A / B | 10.20.11.0/24, 10.20.12.0/24 | 1st / 2nd |
| Private DB A / B | 10.20.21.0/24, 10.20.22.0/24 | 1st / 2nd |

test uses 10.30.0.0/16 and prod 10.40.0.0/16 (same layout), so the three VPCs never overlap.

## Design decisions

| Decision | Why |
|---|---|
| Subnets derived with `cidrsubnet()` | one variable (`vpc_cidr`) drives the whole plan, no hard-coded ranges |
| `for_each` for subnets and associations | stable resource addresses, no index shifting |
| No NAT Gateway, S3 gateway endpoint instead | avoids ~32 USD/month per NAT; enough for `dnf install nginx` |
| Separate route tables per tier | the DB subnets have no route out at all |
| Security-group chaining (not CIDR) | the rule survives scaling and IP changes |
| ASG health check type `ELB` | an instance failing the ALB check is replaced, not just stopped instances |
| Remote state with S3 lockfile | Terraform >= 1.10: no DynamoDB table to pay for/maintain |
| Backend bucket created by `bootstrap/` | solves the chicken-and-egg problem of the state bucket |
