#!/usr/bin/env bash
# Auto Scaling test: temporarily changes the desired capacity.
# Usage: scripts/scale-test.sh <dev|test|prod> [desired_capacity]   (default 3, max_size must allow it)
source "$(dirname "$0")/_common.sh"
need terraform; need aws
D="$(env_dir "${1:-}")"; ASG="$(asg_name "$D")"; NEW="${2:-3}"
show() { aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names "$ASG" \
  --query 'AutoScalingGroups[0].[DesiredCapacity,length(Instances)]' --output text; }
ORIG="$(aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names "$ASG" --query 'AutoScalingGroups[0].DesiredCapacity' --output text)"
echo "Before (desired, instances): $(show)"
aws autoscaling set-desired-capacity --auto-scaling-group-name "$ASG" --desired-capacity "$NEW"
echo "Waiting 90 s for the ASG to react..."; sleep 90
echo "After  (desired, instances): $(show)"
echo "Restoring the original capacity..."
aws autoscaling set-desired-capacity --auto-scaling-group-name "$ASG" --desired-capacity "$ORIG"
echo "Done."
