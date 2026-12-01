#!/usr/bin/env bash
# Shared helpers for the project scripts. Source it, do not run it.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REGION="${AWS_REGION:-us-east-1}"
export AWS_DEFAULT_REGION="$REGION"

need() { command -v "$1" >/dev/null 2>&1 || { echo "ERROR: '$1' is required but not installed." >&2; exit 1; }; }

env_dir() {
  local e="${1:-}"
  case "$e" in dev|test|prod) ;; *) echo "Usage: $0 <dev|test|prod>" >&2; exit 1 ;; esac
  echo "$ROOT/environments/$e"
}

require_db_password() {
  if [ -z "${TF_VAR_db_password:-}" ]; then
    echo "ERROR: export TF_VAR_db_password first (12+ chars, no / @ \" or space)." >&2
    echo "  bash/Git Bash : export TF_VAR_db_password='YourStrongPass123'" >&2
    echo "  PowerShell    : \$env:TF_VAR_db_password = 'YourStrongPass123'" >&2
    exit 1
  fi
}

alb_url() { (cd "$1" && terraform output -raw alb_url); }
asg_name() { (cd "$1" && terraform output -raw autoscaling_group_name); }
