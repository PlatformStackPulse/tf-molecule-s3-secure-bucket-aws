mock_provider "aws" {}

run "creates_secure_bucket_with_defaults" {
  variables {
    name        = "test"
    environment = "dev"
    namespace   = "unit"
  }

  assert {
    condition     = output.bucket_id != null
    error_message = "bucket_id should not be null"
  }

  assert {
    condition     = output.encryption_algorithm == "aws:kms"
    error_message = "Should default to KMS encryption"
  }

  assert {
    condition     = output.versioning_status == "Enabled"
    error_message = "Should default to enabled versioning"
  }
}

run "creates_nothing_when_disabled" {
  variables {
    name        = "test"
    environment = "dev"
    namespace   = "unit"
    enabled     = false
  }

  assert {
    condition     = output.bucket_id == null
    error_message = "bucket_id should be null when disabled"
  }
}
