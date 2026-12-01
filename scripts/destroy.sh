#!/usr/bin/env bash
# Destroys one environment (do this as soon as the demo is over to stop the costs).
# Usage: scripts/destroy.sh <dev|test|prod>
source "$(dirname "$0")/_common.sh"
need terraform
D="$(env_dir "${1:-}")"
require_db_password
cd "$D"
terraform init -input=false
terraform plan -destroy -input=false -no-color | tail -n 5
read -r -p "Type the environment name ('$1') to confirm the destruction: " ans
[ "$ans" = "$1" ] || { echo "Aborted."; exit 0; }
terraform destroy -input=false -auto-approve
echo "Done. RDS deletion can take a few minutes - check the AWS console for leftovers."
