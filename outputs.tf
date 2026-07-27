output "hosted_zone_id" {
  description = "The hosted-zone ID used by the module."
  value       = local.zone_id
}

output "hosted_zone_name_servers" {
  description = "Name servers for a module-created hosted zone. Configure these at the domain registrar."
  value       = var.hosted_zone_id == null ? aws_route53_zone.this[0].name_servers : []
}

output "certificate_arn" {
  description = "The CloudFront ACM certificate ARN."
  value       = aws_acm_certificate.cloudfront.arn
}

output "root_bucket_name" {
  description = "The root-site S3 bucket name, when the root site is enabled."
  value       = var.create_root_site ? local.root_bucket_id : null
}

output "wildcard_bucket_name" {
  description = "The wildcard-site S3 bucket name."
  value       = local.wildcard_bucket_id
}

output "root_distribution_id" {
  description = "The root CloudFront distribution ID, when enabled."
  value       = var.create_root_site ? aws_cloudfront_distribution.root[0].id : null
}

output "root_distribution_domain_name" {
  description = "The root CloudFront distribution domain name, when enabled."
  value       = var.create_root_site ? aws_cloudfront_distribution.root[0].domain_name : null
}

output "wildcard_distribution_id" {
  description = "The wildcard CloudFront distribution ID, when enabled."
  value       = var.create_wildcard_site ? aws_cloudfront_distribution.wildcard[0].id : null
}

output "wildcard_distribution_domain_name" {
  description = "The wildcard CloudFront distribution domain name, when enabled."
  value       = var.create_wildcard_site ? aws_cloudfront_distribution.wildcard[0].domain_name : null
}
