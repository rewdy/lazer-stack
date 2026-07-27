resource "aws_route53_zone" "this" {
  count = var.hosted_zone_id == null ? 1 : 0

  name = var.domain
  tags = merge(local.common_tags, {
    Name = var.domain
  })
}

resource "aws_route53_record" "certificate_validation" {
  for_each = {
    for option in aws_acm_certificate.cloudfront.domain_validation_options : option.domain_name => {
      name   = option.resource_record_name
      record = option.resource_record_value
      type   = option.resource_record_type
    }
  }

  zone_id         = local.zone_id
  name            = each.value.name
  type            = each.value.type
  records         = [each.value.record]
  ttl             = 60
  allow_overwrite = true
}

resource "aws_route53_record" "root_a" {
  count = var.create_dns_records && var.create_root_site ? 1 : 0

  zone_id = local.zone_id
  name    = var.domain
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.root[0].domain_name
    zone_id                = aws_cloudfront_distribution.root[0].hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "root_aaaa" {
  count = var.create_dns_records && var.create_root_site ? 1 : 0

  zone_id = local.zone_id
  name    = var.domain
  type    = "AAAA"

  alias {
    name                   = aws_cloudfront_distribution.root[0].domain_name
    zone_id                = aws_cloudfront_distribution.root[0].hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "www_a" {
  count = var.create_dns_records && var.create_root_site ? 1 : 0

  zone_id = local.zone_id
  name    = "www.${var.domain}"
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.root[0].domain_name
    zone_id                = aws_cloudfront_distribution.root[0].hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "www_aaaa" {
  count = var.create_dns_records && var.create_root_site ? 1 : 0

  zone_id = local.zone_id
  name    = "www.${var.domain}"
  type    = "AAAA"

  alias {
    name                   = aws_cloudfront_distribution.root[0].domain_name
    zone_id                = aws_cloudfront_distribution.root[0].hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "wildcard_a" {
  count = var.create_dns_records && var.create_wildcard_site ? 1 : 0

  zone_id = local.zone_id
  name    = "*.${var.domain}"
  type    = "A"

  alias {
    name                   = aws_cloudfront_distribution.wildcard[0].domain_name
    zone_id                = aws_cloudfront_distribution.wildcard[0].hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "wildcard_aaaa" {
  count = var.create_dns_records && var.create_wildcard_site ? 1 : 0

  zone_id = local.zone_id
  name    = "*.${var.domain}"
  type    = "AAAA"

  alias {
    name                   = aws_cloudfront_distribution.wildcard[0].domain_name
    zone_id                = aws_cloudfront_distribution.wildcard[0].hosted_zone_id
    evaluate_target_health = false
  }
}
