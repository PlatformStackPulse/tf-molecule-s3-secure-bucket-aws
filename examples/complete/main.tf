# -----------------------------------------------------
# Example: Secure S3 Bucket Molecule
# Production-ready bucket with full security controls.
# -----------------------------------------------------

provider "aws" {
  region = "eu-west-2"
}

module "secure_bucket" {
  source = "../../"

  namespace   = "psp"
  environment = "production"
  name        = "app-data"

  # Encryption
  sse_algorithm      = "aws:kms"
  bucket_key_enabled = true
  # kms_master_key_id = aws_kms_key.bucket_key.arn

  # Versioning
  versioning_status = "Enabled"

  # Lifecycle
  lifecycle_rules = [
    {
      id = "transition-to-ia"
      transitions = [{
        days          = 30
        storage_class = "STANDARD_IA"
      }]
    },
    {
      id                                     = "cleanup-multipart"
      abort_incomplete_multipart_upload_days = 7
    }
  ]

  # Logging (optional — set to null to disable)
  # logging_target_bucket_id = module.logs_bucket.bucket_id
  # logging_target_prefix    = "app-data/"
}

output "bucket_id" {
  value = module.secure_bucket.bucket_id
}

output "bucket_arn" {
  value = module.secure_bucket.bucket_arn
}
