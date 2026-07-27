locals {
  common_tags = merge(var.tags, {
    ManagedBy = "terraform"
  })

  root_bucket_name = coalesce(var.root_bucket_name, "${replace(var.domain, ".", "-")}-root-site")
  wildcard_bucket_name = coalesce(
    var.wildcard_bucket_name,
    "${replace(var.domain, ".", "-")}-wildcard-sites"
  )

  zone_id = var.hosted_zone_id != null ? var.hosted_zone_id : aws_route53_zone.this[0].zone_id

  certificate_subject_alternative_names = var.create_root_site ? [
    "*.${var.domain}",
    "www.${var.domain}",
  ] : []

  root_bucket_id = var.create_root_site ? (
    var.create_root_bucket ? aws_s3_bucket.root[0].id : data.aws_s3_bucket.root[0].id
  ) : null
  root_bucket_arn = var.create_root_site ? (
    var.create_root_bucket ? aws_s3_bucket.root[0].arn : data.aws_s3_bucket.root[0].arn
  ) : null
  root_bucket_domain_name = var.create_root_site ? (
    var.create_root_bucket ? aws_s3_bucket.root[0].bucket_regional_domain_name : data.aws_s3_bucket.root[0].bucket_regional_domain_name
  ) : null

  wildcard_bucket_id = var.create_wildcard_site ? (
    var.create_wildcard_bucket ? aws_s3_bucket.wildcard[0].id : data.aws_s3_bucket.wildcard[0].id
  ) : null
  wildcard_bucket_arn = var.create_wildcard_site ? (
    var.create_wildcard_bucket ? aws_s3_bucket.wildcard[0].arn : data.aws_s3_bucket.wildcard[0].arn
  ) : null
  wildcard_bucket_domain_name = var.create_wildcard_site ? (
    var.create_wildcard_bucket ? aws_s3_bucket.wildcard[0].bucket_regional_domain_name : data.aws_s3_bucket.wildcard[0].bucket_regional_domain_name
  ) : null
}
