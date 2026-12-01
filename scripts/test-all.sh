#!/usr/bin/env bash
# Runs the automated mandatory tests: format, validation, plan, web access,
# load distribution and database exposure. Usage: scripts/test-all.sh <dev|test|prod>
source "$(dirname "$0")/_common.sh"
need terraform; need curl; need aws
D="$(env_dir "${1:-}")"
require_db_password
PASS=0; FAIL=0
ok()   { echo "  [PASS] $*"; PASS=$((PASS+1)); }
ko()   { echo "  [FAIL] $*"; FAIL=$((FAIL+1)); }

echo "== 1. Format";     (cd "$ROOT" && terraform fmt -check -recursive >/dev/null) && ok "terraform fmt -check" || ko "terraform fmt -check"
echo "== 2. Validation"; (cd "$D" && terraform init -input=false >/dev/null && terraform validate >/dev/null) && ok "terraform validate" || ko "terraform validate"
echo "== 3. Plan"
rc=0; (cd "$D" && terraform plan -input=false -detailed-exitcode >/dev/null 2>&1) || rc=$?
# exit code 0 = no changes, 2 = changes pending, 1 = error
[ "$rc" -ne 1 ] && ok "terraform plan (no error, exit code $rc)" || ko "terraform plan failed"

URL="$(alb_url "$D" 2>/dev/null || true)"
if [ -z "$URL" ]; then echo "Environment not deployed - skipping live tests."; echo "Result: $PASS passed, $FAIL failed"; exit $FAIL; fi

echo "== 4. Web access ($URL)"
code="$(curl -s -o /dev/null -m 10 -w '%{http_code}' "$URL" || true)"
[ "$code" = "200" ] && ok "HTTP 200 from the ALB" || ko "HTTP $code from the ALB (instances may still be booting)"

echo "== 5. Load distribution (20 requests)"
HOSTS="$(for i in $(seq 1 20); do curl -s -m 5 "$URL" | grep -o 'Instance: [^<]*' ; done | sort | uniq -c)"
echo "$HOSTS" | sed 's/^/     /'
[ "$(echo "$HOSTS" | grep -c .)" -ge 2 ] && ok "at least 2 different instances answered" || ko "only one instance answered"

echo "== 6. Database not reachable from the Internet"
EP="$(cd "$D" && terraform output -raw db_endpoint)"; HOST="${EP%%:*}"
PUB="$(aws rds describe-db-instances --query "DBInstances[?Endpoint.Address=='$HOST'].PubliclyAccessible" --output text)"
[ "$PUB" = "False" ] && ok "RDS PubliclyAccessible = False" || ko "RDS PubliclyAccessible = $PUB"
if (exec 3<>"/dev/tcp/$HOST/3306") 2>/dev/null; then ko "TCP 3306 is reachable from here"; else ok "TCP 3306 not reachable from this machine (timeout/refused)"; fi

echo; echo "Result: $PASS passed, $FAIL failed"; exit $FAIL
