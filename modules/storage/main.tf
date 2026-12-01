data "aws_caller_identity" "current" {}

locals {
  bucket_name = lower("${var.project_name}-${var.environment}-${data.aws_caller_identity.current.account_id}-app")
  tags        = merge({ Project = var.project_name, Environment = var.environment, ManagedBy = "Terraform" }, var.tags)
}

locals {
  bucket_id  = one(concat(aws_s3_bucket.app[*].id, data.aws_s3_bucket.existing[*].id))
  bucket_arn = one(concat(aws_s3_bucket.app[*].arn, data.aws_s3_bucket.existing[*].arn))
}

# Normal mode: Terraform creates the bucket.
resource "aws_s3_bucket" "app" {
  count = var.create_bucket ? 1 : 0

  bucket        = local.bucket_name
  force_destroy = var.force_destroy

  tags = merge(local.tags, { Name = local.bucket_name })
}

# Restricted mode (AWS Academy): the bucket was created with the AWS CLI because a service
# control policy blocks s3:GetBucketObjectLockConfiguration, which the provider calls
# when it reads a bucket it manages. Terraform then only configures the existing bucket.
data "aws_s3_bucket" "existing" {
  count = var.create_bucket ? 0 : 1

  bucket = local.bucket_name
}

resource "aws_s3_bucket_ownership_controls" "app" {
  bucket = local.bucket_id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_versioning" "app" {
  bucket = local.bucket_id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "app" {
  bucket = local.bucket_id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "app" {
  bucket = local.bucket_id

  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "app" {
  bucket = local.bucket_id

  rule {
    id     = "expire-old-versions"
    status = "Enabled"

    filter {}

    noncurrent_version_expiration {
      noncurrent_days = var.noncurrent_version_expiration_days
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }

  depends_on = [aws_s3_bucket_versioning.app]
}

# Refuse any request that is not made over TLS.
data "aws_iam_policy_document" "tls_only" {
  statement {
    sid       = "DenyInsecureTransport"
    effect    = "Deny"
    actions   = ["s3:*"]
    resources = [local.bucket_arn, "${local.bucket_arn}/*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "tls_only" {
  bucket = local.bucket_id
  policy = data.aws_iam_policy_document.tls_only.json

  depends_on = [aws_s3_bucket_public_access_block.app]
}
