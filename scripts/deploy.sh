#!/usr/bin/env bash
# Full local workflow for one environment: fmt -> init -> validate -> plan -> (confirm) apply.
# Usage: scripts/deploy.sh <dev|test|prod>
source "$(dirname "$0")/_common.sh"
need terraform; need aws
D="$(env_dir "${1:-}")"
require_db_password
aws sts get-caller-identity >/dev/null || { echo "AWS credentials are not valid/expired."; exit 1; }

cd "$ROOT"
terraform fmt -check -recursive
cd "$D"
terraform init -input=false
terraform validate
terraform plan -input=false -out=tfplan
terraform show -no-color tfplan > plan.txt
echo
echo "Readable plan saved in $D/plan.txt"
read -r -p "Apply this plan to '$1'? (yes/no) " ans
[ "$ans" = "yes" ] || { echo "Aborted."; exit 0; }
terraform apply -input=false tfplan
echo
terraform output
echo
echo "Wait 3-5 minutes for the instances to become Healthy, then open: $(terraform output -raw alb_url)"
