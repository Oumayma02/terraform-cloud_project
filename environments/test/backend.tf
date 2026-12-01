# Remote state: S3 bucket created by ../../bootstrap (one state file per environment).
# Backend blocks cannot use variables, so the values are written in clear.
terraform {
  backend "s3" {
    bucket       = "terraform-state-cloud5-oumayma-2026"
    key          = "test/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true # S3 native locking (Terraform >= 1.10), no DynamoDB table needed
  }
}
