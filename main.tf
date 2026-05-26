# -----------------------------------------------------
# Molecule: Secure S3 Bucket
# Composes S3 atoms into a production-ready secure bucket.
# -----------------------------------------------------

# --- Core Bucket ---
module "bucket" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-s3-bucket-aws.git?ref=ad2f7ac361eb89f873afe25769246898eb1e34ba"

  context       = module.this.context
  force_destroy = var.force_destroy
}

# --- Public Access Block (always enabled for secure bucket) ---
module "public_access_block" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-s3-bucket-public-access-block-aws.git?ref=e74f430fa513facc43ca4eb7a2e6df9c5a73c03c"

  context   = module.this.context
  bucket_id = coalesce(module.bucket.bucket_id, "disabled")

  block_public_acls       = var.block_public_acls
  block_public_policy     = var.block_public_policy
  ignore_public_acls      = var.ignore_public_acls
  restrict_public_buckets = var.restrict_public_buckets

  depends_on = [module.bucket]
}

# --- Encryption ---
module "encryption" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-s3-bucket-encryption-aws.git?ref=5b5eb7daec3e4181d3d489e2bc82f20fba3dbbb1"

  context   = module.this.context
  bucket_id = coalesce(module.bucket.bucket_id, "disabled")

  sse_algorithm      = var.sse_algorithm
  kms_master_key_id  = var.kms_master_key_id
  bucket_key_enabled = var.bucket_key_enabled

  depends_on = [module.bucket]
}

# --- Versioning ---
module "versioning" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-s3-bucket-versioning-aws.git?ref=3bbd59e43c0e898c509239e9314d1aff2be3a5dd"

  context   = module.this.context
  bucket_id = coalesce(module.bucket.bucket_id, "disabled")

  versioning_status = var.versioning_status

  depends_on = [module.bucket]
}

# --- Bucket Policy (enforce SSL) ---
module "policy" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-s3-bucket-policy-aws.git?ref=cb0244b0055570d82b2d4ddcf464a3d472486fbb"

  context   = module.this.context
  bucket_id = coalesce(module.bucket.bucket_id, "disabled")

  policy = var.bucket_policy != null ? var.bucket_policy : jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "EnforceSSLOnly"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"
        Resource = [
          coalesce(module.bucket.bucket_arn, "arn:aws:s3:::disabled"),
          "${coalesce(module.bucket.bucket_arn, "arn:aws:s3:::disabled")}/*"
        ]
        Condition = {
          Bool = { "aws:SecureTransport" = "false" }
        }
      }
    ]
  })

  depends_on = [module.bucket]
}

# --- Logging (optional) ---
module "logging" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-s3-bucket-logging-aws.git?ref=a06d7acb1baf93e01bd75d9bf0ed1319489a175f"

  enabled = module.this.enabled && var.logging_target_bucket_id != null

  context          = module.this.context
  bucket_id        = coalesce(module.bucket.bucket_id, "disabled")
  target_bucket_id = coalesce(var.logging_target_bucket_id, "placeholder")
  target_prefix    = var.logging_target_prefix

  depends_on = [module.bucket]
}

# --- Lifecycle Configuration (optional) ---
module "lifecycle" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-s3-bucket-lifecycle-configuration-aws.git?ref=c7501f6c88a1d72dcf01c360416c1447f691f07d"

  enabled = module.this.enabled && length(var.lifecycle_rules) > 0

  context         = module.this.context
  bucket_id       = coalesce(module.bucket.bucket_id, "disabled")
  lifecycle_rules = var.lifecycle_rules

  depends_on = [module.bucket]
}
