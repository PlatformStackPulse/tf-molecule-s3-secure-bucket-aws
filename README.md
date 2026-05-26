# tf-molecule-s3-secure-bucket-aws

[![CI](https://github.com/PlatformStackPulse/tf-molecule-s3-secure-bucket-aws/actions/workflows/ci.yml/badge.svg)](https://github.com/PlatformStackPulse/tf-molecule-s3-secure-bucket-aws/actions/workflows/ci.yml)
[![Release](https://github.com/PlatformStackPulse/tf-molecule-s3-secure-bucket-aws/actions/workflows/auto-release.yml/badge.svg)](https://github.com/PlatformStackPulse/tf-molecule-s3-secure-bucket-aws/actions/workflows/auto-release.yml)
[![CodeQL](https://github.com/PlatformStackPulse/tf-molecule-s3-secure-bucket-aws/actions/workflows/codeql.yml/badge.svg)](https://github.com/PlatformStackPulse/tf-molecule-s3-secure-bucket-aws/actions/workflows/codeql.yml)

---

## Purpose

A production-ready S3 bucket molecule that composes multiple atoms to deliver a secure-by-default storage solution. Provides encryption, versioning, public access blocking, and SSL-only access in a single module call.

## Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│  tf-molecule-s3-secure-bucket-aws                                           │
│                                                                             │
│  ┌──────────────────┐                                                       │
│  │ tf-atom-s3-      │──────────────────────────────────────────┐            │
│  │ bucket-aws       │                                          │            │
│  │ (core bucket)    │                                          │            │
│  └────────┬─────────┘                                          │            │
│           │ bucket_id                                          │            │
│           ├─────────────────┬──────────────────┬───────────────┤            │
│           ▼                 ▼                  ▼               ▼            │
│  ┌────────────────┐ ┌──────────────┐ ┌──────────────┐ ┌──────────────┐    │
│  │ public-access- │ │ encryption   │ │ versioning   │ │ policy       │    │
│  │ block          │ │ (KMS/AES256) │ │ (Enabled)    │ │ (SSL-only)   │    │
│  │ (all blocked)  │ │              │ │              │ │              │    │
│  └────────────────┘ └──────────────┘ └──────────────┘ └──────────────┘    │
│           │                                                                 │
│           ├─────────────────────────────────────────┐                       │
│           ▼                                         ▼                       │
│  ┌────────────────┐                       ┌──────────────────┐             │
│  │ logging        │                       │ lifecycle        │             │
│  │ (optional)     │                       │ (optional)       │             │
│  └────────────────┘                       └──────────────────┘             │
└─────────────────────────────────────────────────────────────────────────────┘
```

## Scope

| In Scope | Out of Scope |
|----------|--------------|
| Bucket creation with tf-label naming | CORS configuration (add separately) |
| Public access block (all 4 controls) | Website hosting (add separately) |
| Server-side encryption (KMS default) | Event notifications (add separately) |
| Object versioning (Enabled default) | Replication configuration |
| Bucket policy (SSL enforcement) | Object lock |
| Access logging (optional) | CloudFront distribution |
| Lifecycle rules (optional) | Cross-account access |

## Features

- **Secure by default** — encryption, versioning, public access block, SSL-only policy
- **Composed from atoms** — each concern is a separate, tested module
- **Optional logging** — enable by providing a target bucket
- **Optional lifecycle** — configure transitions and expiration rules
- **Custom policy support** — override default SSL-only policy
- **CMK support** — bring your own KMS key for encryption
- **Single call** — one module block gives you a fully-secured bucket

## Usage

### Minimal (secure defaults)

```hcl
module "secure_bucket" {
  source = "github.com/PlatformStackPulse/tf-molecule-s3-secure-bucket-aws?ref=v1.0.0"

  namespace   = "myorg"
  environment = "production"
  name        = "app-data"
}
```

### Full configuration

```hcl
module "secure_bucket" {
  source = "github.com/PlatformStackPulse/tf-molecule-s3-secure-bucket-aws?ref=v1.0.0"

  namespace   = "myorg"
  environment = "production"
  name        = "app-data"

  # Encryption with CMK
  sse_algorithm     = "aws:kms"
  kms_master_key_id = aws_kms_key.bucket.arn

  # Versioning
  versioning_status = "Enabled"

  # Logging
  logging_target_bucket_id = module.logs_bucket.bucket_id
  logging_target_prefix    = "app-data/"

  # Lifecycle
  lifecycle_rules = [
    {
      id = "archive-old-data"
      transitions = [
        { days = 30, storage_class = "STANDARD_IA" },
        { days = 90, storage_class = "GLACIER" }
      ]
      expiration_days = 365
    },
    {
      id = "cleanup-multipart"
      abort_incomplete_multipart_upload_days = 7
    }
  ]
}
```

## Composed Atoms

| Atom | Role in Molecule | Default |
|------|-----------------|---------|
| [`tf-atom-s3-bucket-aws`](https://github.com/PlatformStackPulse/tf-atom-s3-bucket-aws) | Core bucket | Always created |
| [`tf-atom-s3-bucket-public-access-block-aws`](https://github.com/PlatformStackPulse/tf-atom-s3-bucket-public-access-block-aws) | Block all public access | All 4 controls = true |
| [`tf-atom-s3-bucket-encryption-aws`](https://github.com/PlatformStackPulse/tf-atom-s3-bucket-encryption-aws) | Encryption at rest | aws:kms with Bucket Key |
| [`tf-atom-s3-bucket-versioning-aws`](https://github.com/PlatformStackPulse/tf-atom-s3-bucket-versioning-aws) | Object versioning | Enabled |
| [`tf-atom-s3-bucket-policy-aws`](https://github.com/PlatformStackPulse/tf-atom-s3-bucket-policy-aws) | Bucket policy | SSL-only enforcement |
| [`tf-atom-s3-bucket-logging-aws`](https://github.com/PlatformStackPulse/tf-atom-s3-bucket-logging-aws) | Access logging | Disabled (set target to enable) |
| [`tf-atom-s3-bucket-lifecycle-configuration-aws`](https://github.com/PlatformStackPulse/tf-atom-s3-bucket-lifecycle-configuration-aws) | Lifecycle rules | Disabled (set rules to enable) |

## Module Documentation

<!-- BEGIN_TF_DOCS -->
<!-- END_TF_DOCS -->
