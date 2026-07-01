# tf-molecule-s3-secure-bucket-aws

[![CI](https://github.com/PlatformStackPulse/tf-molecule-s3-secure-bucket-aws/actions/workflows/ci.yml/badge.svg)](https://github.com/PlatformStackPulse/tf-molecule-s3-secure-bucket-aws/actions/workflows/ci.yml)
[![Release](https://github.com/PlatformStackPulse/tf-molecule-s3-secure-bucket-aws/actions/workflows/auto-release.yml/badge.svg)](https://github.com/PlatformStackPulse/tf-molecule-s3-secure-bucket-aws/actions/workflows/auto-release.yml)
[![CodeQL](https://github.com/PlatformStackPulse/tf-molecule-s3-secure-bucket-aws/actions/workflows/codeql.yml/badge.svg)](https://github.com/PlatformStackPulse/tf-molecule-s3-secure-bucket-aws/actions/workflows/codeql.yml)
[![Changelog](https://github.com/PlatformStackPulse/tf-molecule-s3-secure-bucket-aws/actions/workflows/changelog.yml/badge.svg)](https://github.com/PlatformStackPulse/tf-molecule-s3-secure-bucket-aws/actions/workflows/changelog.yml)
[![Latest Release](https://img.shields.io/github/v/release/PlatformStackPulse/tf-molecule-s3-secure-bucket-aws?sort=semver)](https://github.com/PlatformStackPulse/tf-molecule-s3-secure-bucket-aws/releases)
![Terraform](https://img.shields.io/badge/terraform-%3E%3D1.6.0-blueviolet?logo=terraform)
![License](https://img.shields.io/github/license/PlatformStackPulse/tf-molecule-s3-secure-bucket-aws)

---

## Purpose

A production-ready S3 bucket molecule that composes multiple atoms to deliver a secure-by-default storage solution. Provides encryption, versioning, public access blocking, and SSL-only access in a single module call. Designed for workloads requiring data-at-rest protection, audit compliance, and tamper-proof object history.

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
| Bucket creation with tf-label naming | CORS configuration (→ `tf-molecule-s3-static-site-aws`) |
| Public access block (all 4 controls) | Website hosting (→ `tf-molecule-s3-static-site-aws`) |
| Server-side encryption (KMS default) | Event notifications (→ `tf-molecule-s3-event-pipeline-aws`) |
| Object versioning (Enabled default) | Replication configuration |
| Bucket policy (SSL enforcement) | Object lock |
| Access logging (optional) | CloudFront distribution (→ `tf-molecule-s3-web-hosting-aws`) |
| Lifecycle rules (optional) | Cross-account access |

## Features

- **Secure by default** — encryption, versioning, public access block, SSL-only policy
- **Composed from atoms** — each concern is a separate, tested module
- **Optional logging** — enable by providing a target bucket
- **Optional lifecycle** — configure transitions and expiration rules
- **Custom policy support** — override default SSL-only policy
- **CMK support** — bring your own KMS key for encryption
- **Single call** — one module block gives you a fully-secured bucket
- **Context propagation** — inherits namespace, environment, stage, name via tf-label

## Usage

### Minimal (secure defaults)

```hcl
module "secure_bucket" {
  source = "git::https://github.com/PlatformStackPulse/tf-molecule-s3-secure-bucket-aws.git?ref=v1.0.0"

  namespace   = "myorg"
  environment = "production"
  name        = "app-data"
}
```

### Full configuration

```hcl
module "secure_bucket" {
  source = "git::https://github.com/PlatformStackPulse/tf-molecule-s3-secure-bucket-aws.git?ref=v1.0.0"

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

## CI/CD Workflows

| Workflow | Trigger | Purpose |
|----------|---------|---------|
| `ci.yml` | Push/PR to main, feature branches | Format, validate, lint, test, security |
| `auto-release.yml` | CI passes on main | Semantic version tag + GitHub Release + artifacts |
| `preview-release.yml` | CI passes on feature branch | Pre-release tag for testing |
| `codeql.yml` | Weekly + push main | SAST security analysis |
| `changelog.yml` | Push main | Auto-update CHANGELOG.md |
| `dependencies.yml` | Weekly | Check for provider updates |

## Module Documentation

<!-- BEGIN_TF_DOCS -->
### Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.6.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.0.0 |

### Providers

No providers.

### Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_bucket"></a> [bucket](#module\_bucket) | git::https://github.com/PlatformStackPulse/tf-atom-s3-bucket-aws.git | ad2f7ac361eb89f873afe25769246898eb1e34ba |
| <a name="module_encryption"></a> [encryption](#module\_encryption) | git::https://github.com/PlatformStackPulse/tf-atom-s3-bucket-encryption-aws.git | 5b5eb7daec3e4181d3d489e2bc82f20fba3dbbb1 |
| <a name="module_lifecycle"></a> [lifecycle](#module\_lifecycle) | git::https://github.com/PlatformStackPulse/tf-atom-s3-bucket-lifecycle-configuration-aws.git | c7501f6c88a1d72dcf01c360416c1447f691f07d |
| <a name="module_logging"></a> [logging](#module\_logging) | git::https://github.com/PlatformStackPulse/tf-atom-s3-bucket-logging-aws.git | a06d7acb1baf93e01bd75d9bf0ed1319489a175f |
| <a name="module_policy"></a> [policy](#module\_policy) | git::https://github.com/PlatformStackPulse/tf-atom-s3-bucket-policy-aws.git | cb0244b0055570d82b2d4ddcf464a3d472486fbb |
| <a name="module_public_access_block"></a> [public\_access\_block](#module\_public\_access\_block) | git::https://github.com/PlatformStackPulse/tf-atom-s3-bucket-public-access-block-aws.git | e74f430fa513facc43ca4eb7a2e6df9c5a73c03c |
| <a name="module_this"></a> [this](#module\_this) | git::https://github.com/PlatformStackPulse/tf-label.git | v1.0.0 |
| <a name="module_versioning"></a> [versioning](#module\_versioning) | git::https://github.com/PlatformStackPulse/tf-atom-s3-bucket-versioning-aws.git | 3bbd59e43c0e898c509239e9314d1aff2be3a5dd |

### Resources

No resources.

### Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_attributes"></a> [attributes](#input\_attributes) | ID element. Additional attributes (e.g. `workers` or `cluster`) to add to `id`,<br/>in the order they appear in the list. New attributes are appended to the<br/>end of the list. The elements of the list are joined by the `delimiter`<br/>and treated as a single ID element. | `list(string)` | `[]` | no |
| <a name="input_block_public_acls"></a> [block\_public\_acls](#input\_block\_public\_acls) | Whether to block public ACLs | `bool` | `true` | no |
| <a name="input_block_public_policy"></a> [block\_public\_policy](#input\_block\_public\_policy) | Whether to block public bucket policies | `bool` | `true` | no |
| <a name="input_bucket_key_enabled"></a> [bucket\_key\_enabled](#input\_bucket\_key\_enabled) | Whether to use S3 Bucket Key for SSE-KMS | `bool` | `true` | no |
| <a name="input_bucket_policy"></a> [bucket\_policy](#input\_bucket\_policy) | Custom bucket policy JSON. If null, enforces SSL-only access. | `string` | `null` | no |
| <a name="input_context"></a> [context](#input\_context) | Single object for setting entire context at once.<br/>See description of individual variables for details.<br/>Leave string and numeric variables as `null` to use default value.<br/>Individual variable settings (non-null) override settings in context object,<br/>except for attributes and tags, which are merged. | <pre>object({<br/>    enabled             = optional(bool, true)<br/>    namespace           = optional(string, null)<br/>    tenant              = optional(string, null)<br/>    environment         = optional(string, null)<br/>    stage               = optional(string, null)<br/>    name                = optional(string, null)<br/>    delimiter           = optional(string, null)<br/>    attributes          = optional(list(string), [])<br/>    tags                = optional(map(string), {})<br/>    label_order         = optional(list(string), null)<br/>    regex_replace_chars = optional(string, null)<br/>    id_length_limit     = optional(number, null)<br/>    label_key_case      = optional(string, null)<br/>    label_value_case    = optional(string, null)<br/>    labels_as_tags      = optional(set(string), null)<br/>    descriptor_formats = optional(map(object({<br/>      format = string<br/>      labels = list(string)<br/>    })), {})<br/>  })</pre> | `{}` | no |
| <a name="input_delimiter"></a> [delimiter](#input\_delimiter) | Delimiter to be used between ID elements.<br/>Defaults to `-` (hyphen). Set to `""` to use no delimiter at all. | `string` | `null` | no |
| <a name="input_descriptor_formats"></a> [descriptor\_formats](#input\_descriptor\_formats) | Describe additional descriptors to be output in the `descriptors` output map.<br/>Map of maps. Keys are names of descriptors. Values are maps of the form<br/>`{<br/>   format = string<br/>   labels = list(string)<br/>}`<br/>`format` is a Terraform format string to be passed to the `format()` function.<br/>`labels` is a list of labels, in order, to pass to `format()` function.<br/>Label values will be normalized before being passed to `format()` so they will be<br/>identical to how they appear in `id`.<br/>Default is `{}` (`descriptors` output will be empty). | <pre>map(object({<br/>    format = string<br/>    labels = list(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_enabled"></a> [enabled](#input\_enabled) | Set to false to prevent the module from creating any resources. | `bool` | `null` | no |
| <a name="input_environment"></a> [environment](#input\_environment) | ID element. Usually used for region e.g. 'uw2', 'us-west-2', OR role 'prod', 'staging', 'dev', 'UAT'. | `string` | `null` | no |
| <a name="input_force_destroy"></a> [force\_destroy](#input\_force\_destroy) | Allow Terraform to destroy non-empty bucket | `bool` | `false` | no |
| <a name="input_id_length_limit"></a> [id\_length\_limit](#input\_id\_length\_limit) | Limit `id` to this many characters (minimum 6).<br/>Set to `0` for unlimited length.<br/>Set to `null` to keep the existing setting, which defaults to `0`.<br/>Does not affect `id_full`. | `number` | `null` | no |
| <a name="input_ignore_public_acls"></a> [ignore\_public\_acls](#input\_ignore\_public\_acls) | Whether to ignore public ACLs | `bool` | `true` | no |
| <a name="input_kms_master_key_id"></a> [kms\_master\_key\_id](#input\_kms\_master\_key\_id) | KMS key ARN or ID. If null, uses AWS-managed key | `string` | `null` | no |
| <a name="input_label_key_case"></a> [label\_key\_case](#input\_label\_key\_case) | Controls the letter case of the `tags` keys (label names) for tags generated by this module.<br/>Does not affect keys of tags passed in via the `tags` input.<br/>Possible values: `lower`, `title`, `upper`.<br/>Default value: `title`. | `string` | `null` | no |
| <a name="input_label_order"></a> [label\_order](#input\_label\_order) | The order in which the labels (ID elements) appear in the `id`.<br/>Defaults to ["namespace", "environment", "stage", "name", "attributes"].<br/>You can omit any of the 6 labels ("tenant" is the 6th), but at least one must be present. | `list(string)` | `null` | no |
| <a name="input_label_value_case"></a> [label\_value\_case](#input\_label\_value\_case) | Controls the letter case of ID elements (labels) as included in `id`,<br/>set as tag values, and output by this module individually.<br/>Does not affect values of tags passed in via the `tags` input.<br/>Possible values: `lower`, `title`, `upper` and `none` (no transformation).<br/>Set this to `title` and set `delimiter` to `""` to yield Pascal Case IDs.<br/>Default value: `lower`. | `string` | `null` | no |
| <a name="input_labels_as_tags"></a> [labels\_as\_tags](#input\_labels\_as\_tags) | Set of labels (ID elements) to include as tags in the `tags` output.<br/>Default is to include all labels.<br/>Tags with empty values will not be included in the `tags` output.<br/>Set to `[]` to suppress all generated tags.<br/>Note: The value of the `name` tag, if included, will be the `id`, not the `name`. | `set(string)` | `null` | no |
| <a name="input_lifecycle_rules"></a> [lifecycle\_rules](#input\_lifecycle\_rules) | Lifecycle rules. Empty list disables lifecycle configuration. | <pre>list(object({<br/>    id     = string<br/>    status = optional(string, "Enabled")<br/>    prefix = optional(string, null)<br/>    transitions = optional(list(object({<br/>      days          = number<br/>      storage_class = string<br/>    })), [])<br/>    noncurrent_version_transitions = optional(list(object({<br/>      noncurrent_days = number<br/>      storage_class   = string<br/>    })), [])<br/>    expiration_days                        = optional(number, null)<br/>    noncurrent_version_expiration_days     = optional(number, null)<br/>    abort_incomplete_multipart_upload_days = optional(number, null)<br/>  }))</pre> | `[]` | no |
| <a name="input_logging_target_bucket_id"></a> [logging\_target\_bucket\_id](#input\_logging\_target\_bucket\_id) | Target bucket for access logs. Set to null to disable logging. | `string` | `null` | no |
| <a name="input_logging_target_prefix"></a> [logging\_target\_prefix](#input\_logging\_target\_prefix) | Prefix for log object keys | `string` | `"logs/"` | no |
| <a name="input_name"></a> [name](#input\_name) | ID element. Usually the component or solution name, e.g. 'app' or 'jenkins'.<br/>This is the only ID element not also included as a `tag`.<br/>The "name" tag is set to the full `id` string. There is no tag with the value of the `name` input. | `string` | `null` | no |
| <a name="input_namespace"></a> [namespace](#input\_namespace) | ID element. Usually an abbreviation of your organization name, e.g. 'eg' or 'cp', to help ensure generated IDs are globally unique. | `string` | `null` | no |
| <a name="input_regex_replace_chars"></a> [regex\_replace\_chars](#input\_regex\_replace\_chars) | Terraform regular expression (regex) string.<br/>Characters matching the regex will be removed from the ID elements.<br/>If not set, `"/[^a-zA-Z0-9-]/"` is used to remove all characters other than hyphens, letters and digits. | `string` | `null` | no |
| <a name="input_restrict_public_buckets"></a> [restrict\_public\_buckets](#input\_restrict\_public\_buckets) | Whether to restrict public bucket policies | `bool` | `true` | no |
| <a name="input_sse_algorithm"></a> [sse\_algorithm](#input\_sse\_algorithm) | Server-side encryption algorithm (aws:kms, aws:kms:dsse, or AES256) | `string` | `"aws:kms"` | no |
| <a name="input_stage"></a> [stage](#input\_stage) | ID element. Usually used to indicate role, e.g. 'prod', 'staging', 'source', 'build', 'test', 'deploy', 'release'. | `string` | `null` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional tags (e.g. `{'BusinessUnit': 'XYZ'}`).<br/>Neither the tag keys nor the tag values will be modified by this module. | `map(string)` | `{}` | no |
| <a name="input_tenant"></a> [tenant](#input\_tenant) | ID element. A customer identifier, indicating who this instance of a resource is for. | `string` | `null` | no |
| <a name="input_versioning_status"></a> [versioning\_status](#input\_versioning\_status) | Versioning status: Enabled, Suspended, or Disabled | `string` | `"Enabled"` | no |

### Outputs

| Name | Description |
|------|-------------|
| <a name="output_bucket_arn"></a> [bucket\_arn](#output\_bucket\_arn) | ARN of the bucket |
| <a name="output_bucket_domain_name"></a> [bucket\_domain\_name](#output\_bucket\_domain\_name) | Domain name of the bucket |
| <a name="output_bucket_id"></a> [bucket\_id](#output\_bucket\_id) | Name of the bucket |
| <a name="output_bucket_regional_domain_name"></a> [bucket\_regional\_domain\_name](#output\_bucket\_regional\_domain\_name) | Regional domain name of the bucket |
| <a name="output_enabled"></a> [enabled](#output\_enabled) | Whether the module is enabled. |
| <a name="output_encryption_algorithm"></a> [encryption\_algorithm](#output\_encryption\_algorithm) | Encryption algorithm in use |
| <a name="output_versioning_status"></a> [versioning\_status](#output\_versioning\_status) | Versioning status |
<!-- END_TF_DOCS -->

## Tests

Unit tests run with the native `terraform test` framework against a mocked AWS
provider — no credentials and no real infrastructure required. They plan the
module and assert on values that are known at plan time (the `enabled` flag and
input pass-through outputs such as `encryption_algorithm` and
`versioning_status`), covering the enabled path, a custom-encryption override,
and the `enabled = false` no-op path.

```bash
make test-unit
# or directly:
terraform init -backend=false
terraform test -test-directory=tests/unit -verbose
```

Integration tests (which provision real AWS resources and require credentials)
live under `tests/integration` and run with:

```bash
make test-integration
# or directly:
terraform test -test-directory=tests/integration -verbose
```

## Contributing

1. Create a feature branch from `main`
2. Run `make fmt && make lint && make docs && make test`
3. Submit a PR — CI must pass before merge
4. Squash merge to `main` triggers auto-release
