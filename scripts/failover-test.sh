#!/usr/bin/env bash
# Failure test: stops one instance and checks that the service stays available.
# Usage: scripts/failover-test.sh <dev|test|prod>
source "$(dirname "$0")/_common.sh"
need terraform; need aws; need curl
D="$(env_dir "${1:-}")"
URL="$(alb_url "$D")"; ASG="$(asg_name "$D")"

echo "Instances before:"
aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names "$ASG" \
  --query 'AutoScalingGroups[0].Instances[].[InstanceId,AvailabilityZone,LifecycleState,HealthStatus]' --output table
VICTIM="$(aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names "$ASG" \
  --query 'AutoScalingGroups[0].Instances[0].InstanceId' --output text)"
echo ">> Stopping $VICTIM"
aws ec2 stop-instances --instance-ids "$VICTIM" >/dev/null

echo ">> Probing $URL every 3 s for 2 minutes (every line should be 200)"
ERR=0
for i in $(seq 1 40); do
  code="$(curl -s -o /dev/null -m 5 -w '%{http_code}' "$URL" || echo 000)"
  who="$(curl -s -m 5 "$URL" | grep -o 'Instance: [^<]*' || true)"
  echo "$(date +%T)  HTTP $code  $who"
  [ "$code" = "200" ] || ERR=$((ERR+1))
  sleep 3
done
echo
[ $ERR -eq 0 ] && echo "RESULT: service stayed available (0 errors)." || echo "RESULT: $ERR failed probes (a few can happen while the ALB detects the failure)."
echo "The ASG will replace the stopped instance automatically (ELB health check):"
aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names "$ASG" \
  --query 'AutoScalingGroups[0].Instances[].[InstanceId,AvailabilityZone,LifecycleState,HealthStatus]' --output table
