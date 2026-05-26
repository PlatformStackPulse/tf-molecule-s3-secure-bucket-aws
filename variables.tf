# -----------------------------------------------------------------------------
# Module-Specific Variables
# -----------------------------------------------------------------------------

variable "force_destroy" {
  description = "Allow Terraform to destroy non-empty bucket"
  type        = bool
  default     = false
}

# --- Public Access Block ---
variable "block_public_acls" {
  description = "Whether to block public ACLs"
  type        = bool
  default     = true
}

variable "block_public_policy" {
  description = "Whether to block public bucket policies"
  type        = bool
  default     = true
}

variable "ignore_public_acls" {
  description = "Whether to ignore public ACLs"
  type        = bool
  default     = true
}

variable "restrict_public_buckets" {
  description = "Whether to restrict public bucket policies"
  type        = bool
  default     = true
}

# --- Encryption ---
variable "sse_algorithm" {
  description = "Server-side encryption algorithm (aws:kms, aws:kms:dsse, or AES256)"
  type        = string
  default     = "aws:kms"
}

variable "kms_master_key_id" {
  description = "KMS key ARN or ID. If null, uses AWS-managed key"
  type        = string
  default     = null
}

variable "bucket_key_enabled" {
  description = "Whether to use S3 Bucket Key for SSE-KMS"
  type        = bool
  default     = true
}

# --- Versioning ---
variable "versioning_status" {
  description = "Versioning status: Enabled, Suspended, or Disabled"
  type        = string
  default     = "Enabled"
}

# --- Bucket Policy ---
variable "bucket_policy" {
  description = "Custom bucket policy JSON. If null, enforces SSL-only access."
  type        = string
  default     = null
}

# --- Logging ---
variable "logging_target_bucket_id" {
  description = "Target bucket for access logs. Set to null to disable logging."
  type        = string
  default     = null
}

variable "logging_target_prefix" {
  description = "Prefix for log object keys"
  type        = string
  default     = "logs/"
}

# --- Lifecycle ---
variable "lifecycle_rules" {
  description = "Lifecycle rules. Empty list disables lifecycle configuration."
  type = list(object({
    id     = string
    status = optional(string, "Enabled")
    prefix = optional(string, null)
    transitions = optional(list(object({
      days          = number
      storage_class = string
    })), [])
    noncurrent_version_transitions = optional(list(object({
      noncurrent_days = number
      storage_class   = string
    })), [])
    expiration_days                        = optional(number, null)
    noncurrent_version_expiration_days     = optional(number, null)
    abort_incomplete_multipart_upload_days = optional(number, null)
  }))
  default = []
}
