resource "aws_acm_certificate" "cloudfront" {
  provider = aws.us_east_1

  domain_name               = var.create_root_site ? var.domain : "*.${var.domain}"
  subject_alternative_names = local.certificate_subject_alternative_names
  validation_method         = "DNS"

  tags = merge(local.common_tags, {
    Name = var.domain
  })

  lifecycle {
    create_before_destroy = true

    precondition {
      condition     = var.create_root_site || var.create_wildcard_site
      error_message = "At least one of create_root_site or create_wildcard_site must be true."
    }
  }
}

resource "aws_acm_certificate_validation" "cloudfront" {
  provider = aws.us_east_1

  certificate_arn         = aws_acm_certificate.cloudfront.arn
  validation_record_fqdns = [for record in aws_route53_record.certificate_validation : record.fqdn]
}
