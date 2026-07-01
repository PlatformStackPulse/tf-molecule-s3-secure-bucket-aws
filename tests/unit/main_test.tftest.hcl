mock_provider "aws" {}

# Shared inputs for every run block: the null-label identity plus this
# module's own required inputs (all module vars have defaults, so only the
# label identity is strictly required to plan).
variables {
  namespace = "eg"
  stage     = "test"
  name      = "thing"
}

# When enabled (the default), the secure bucket and its companion resources
# are planned. We assert on values that are KNOWN at plan time under a mock
# provider: the module-enabled flag and the input pass-through outputs.
run "creates_when_enabled" {
  command = plan

  assert {
    condition     = output.enabled == true
    error_message = "Module should report enabled == true by default."
  }

  assert {
    condition     = output.encryption_algorithm == "aws:kms"
    error_message = "Secure bucket should default to aws:kms encryption."
  }

  assert {
    condition     = output.versioning_status == "Enabled"
    error_message = "Secure bucket should default to Enabled versioning."
  }
}

# A non-default custom encryption input must flow through to the output,
# proving the module wires var.sse_algorithm into the encryption atom.
run "honors_custom_encryption_algorithm" {
  command = plan

  variables {
    sse_algorithm      = "AES256"
    bucket_key_enabled = false
  }

  assert {
    condition     = output.encryption_algorithm == "AES256"
    error_message = "Custom sse_algorithm should pass through to encryption_algorithm output."
  }
}

# When disabled via the null-label `enabled` flag, no resources are created
# and the identity output must report disabled.
run "disabled_creates_nothing" {
  command = plan

  variables {
    enabled = false
    # Supply an explicit policy so the default SSL policy does not interpolate
    # the (null-when-disabled) bucket ARN under the mock provider.
    bucket_policy = "{}"
  }

  assert {
    condition     = output.enabled == false
    error_message = "Module should report enabled == false when enabled = false."
  }
}
