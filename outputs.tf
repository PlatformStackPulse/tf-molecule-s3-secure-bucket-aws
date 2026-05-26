output "enabled" {
  description = "Whether the module is enabled."
  value       = local.enabled
}

output "bucket_id" {
  description = "Name of the bucket"
  value       = module.bucket.bucket_id
}

output "bucket_arn" {
  description = "ARN of the bucket"
  value       = module.bucket.bucket_arn
}

output "bucket_regional_domain_name" {
  description = "Regional domain name of the bucket"
  value       = module.bucket.bucket_regional_domain_name
}

output "bucket_domain_name" {
  description = "Domain name of the bucket"
  value       = module.bucket.bucket_domain_name
}

output "encryption_algorithm" {
  description = "Encryption algorithm in use"
  value       = module.encryption.sse_algorithm
}

output "versioning_status" {
  description = "Versioning status"
  value       = module.versioning.versioning_status
}
