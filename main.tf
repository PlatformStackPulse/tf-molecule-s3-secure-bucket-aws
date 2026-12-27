# -----------------------------------------------------
# Molecule: Secure S3 Bucket
# Composes S3 atoms into a production-ready secure bucket.
# -----------------------------------------------------

# --- Core Bucket ---
module "bucket" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-s3-bucket-aws.git?ref=v1.0.4"

  context       = module.this.context
  force_destroy = var.force_destroy
}

# --- Public Access Block (always enabled for secure bucket) ---
module "public_access_block" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-s3-bucket-public-access-block-aws.git?ref=v1.1.0"

  context   = module.this.context
  bucket_id = module.bucket.bucket_id

  block_public_acls       = var.block_public_acls
  block_public_policy     = var.block_public_policy
  ignore_public_acls      = var.ignore_public_acls
  restrict_public_buckets = var.restrict_public_buckets

  depends_on = [module.bucket]
}

# --- Encryption ---
module "encryption" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-s3-bucket-encryption-aws.git?ref=v1.1.0"

  context   = module.this.context
  bucket_id = module.bucket.bucket_id

  sse_algorithm      = var.sse_algorithm
  kms_master_key_id  = var.kms_master_key_id
  bucket_key_enabled = var.bucket_key_enabled

  depends_on = [module.bucket]
}

# --- Versioning ---
module "versioning" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-s3-bucket-versioning-aws.git?ref=v1.1.0"

  context   = module.this.context
  bucket_id = module.bucket.bucket_id

  versioning_status = var.versioning_status

  depends_on = [module.bucket]
}

# --- Bucket Policy (enforce SSL) ---
module "policy" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-s3-bucket-policy-aws.git?ref=v1.1.0"

  context   = module.this.context
  bucket_id = module.bucket.bucket_id

  policy = var.bucket_policy != null ? var.bucket_policy : jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "EnforceSSLOnly"
        Effect    = "Deny"
        Principal = "*"
        Action    = "s3:*"
        Resource = [
          module.bucket.bucket_arn,
          "${module.bucket.bucket_arn}/*"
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
  source = "git::https://github.com/PlatformStackPulse/tf-atom-s3-bucket-logging-aws.git?ref=v1.1.0"
  count  = var.logging_target_bucket_id != null ? 1 : 0

  context          = module.this.context
  bucket_id        = module.bucket.bucket_id
  target_bucket_id = var.logging_target_bucket_id
  target_prefix    = var.logging_target_prefix

  depends_on = [module.bucket]
}

# --- Lifecycle Configuration (optional) ---
module "lifecycle" {
  source = "git::https://github.com/PlatformStackPulse/tf-atom-s3-bucket-lifecycle-configuration-aws.git?ref=v1.1.1" # v1.1.1
  count  = length(var.lifecycle_rules) > 0 ? 1 : 0

  context         = module.this.context
  bucket_id       = module.bucket.bucket_id
  lifecycle_rules = var.lifecycle_rules

  depends_on = [module.bucket]
}
