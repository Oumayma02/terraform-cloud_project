#!/usr/bin/env bash
# Creates the remote-state S3 bucket with the AWS CLI (run once, before any environment).
#
# Why the CLI and not `terraform apply` in bootstrap/? On AWS Academy a service control policy
# denies s3:GetBucketObjectLockConfiguration, a read call the Terraform AWS provider makes on every
# bucket it manages, so Terraform fails with "explicit deny in a service control policy".
# The CLI never makes that call. The result is the same bucket: versioned, encrypted, private, TLS-only.
#
# Usage: scripts/bootstrap.sh [bucket-name]     (default: the name used by environments/*/backend.tf)
source "$(dirname "$0")/_common.sh"
need aws
BUCKET="${1:-terraform-state-cloud5-oumayma-2026}"

aws sts get-caller-identity >/dev/null || { echo "AWS credentials are not valid/expired."; exit 1; }

echo "== 1/6 create bucket $BUCKET ($REGION)"
if aws s3api head-bucket --bucket "$BUCKET" 2>/dev/null; then
  echo "   already exists and is yours, continuing"
else
  if [ "$REGION" = "us-east-1" ]; then
    aws s3api create-bucket --bucket "$BUCKET" --region "$REGION"
  else
    aws s3api create-bucket --bucket "$BUCKET" --region "$REGION" \
      --create-bucket-configuration "LocationConstraint=$REGION"
  fi
fi

echo "== 2/6 versioning"
aws s3api put-bucket-versioning --bucket "$BUCKET" \
  --versioning-configuration Status=Enabled

echo "== 3/6 encryption (AES256)"
aws s3api put-bucket-encryption --bucket "$BUCKET" \
  --server-side-encryption-configuration \
  '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'

echo "== 4/6 block all public access"
aws s3api put-public-access-block --bucket "$BUCKET" \
  --public-access-block-configuration \
  BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

echo "== 5/6 TLS-only bucket policy"
POLICY=$(cat <<JSON
{"Version":"2012-10-17","Statement":[{"Sid":"DenyInsecureTransport","Effect":"Deny","Principal":"*","Action":"s3:*","Resource":["arn:aws:s3:::$BUCKET","arn:aws:s3:::$BUCKET/*"],"Condition":{"Bool":{"aws:SecureTransport":"false"}}}]}
JSON
)
aws s3api put-bucket-policy --bucket "$BUCKET" --policy "$POLICY" \
  || echo "   WARNING: bucket policy refused (policy restrictions); document it in docs/security.md"

echo "== 6/6 expire old state versions after 90 days"
aws s3api put-bucket-lifecycle-configuration --bucket "$BUCKET" \
  --lifecycle-configuration \
  '{"Rules":[{"ID":"expire-old-state-versions","Status":"Enabled","Filter":{},"NoncurrentVersionExpiration":{"NoncurrentDays":90}}]}' \
  || echo "   WARNING: lifecycle rule refused, not critical"

echo
echo "Done. Verify:"
aws s3api get-bucket-versioning --bucket "$BUCKET"
aws s3api get-public-access-block --bucket "$BUCKET"
echo "Next: cd environments/dev && terraform init"
