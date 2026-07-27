resource "aws_cloudfront_origin_access_control" "root" {
  count = var.create_root_site ? 1 : 0

  name                              = "${var.domain}-root-s3"
  description                       = "CloudFront access to the ${var.domain} root bucket"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_origin_access_control" "wildcard" {
  count = var.create_wildcard_site ? 1 : 0

  name                              = "${var.domain}-wildcard-s3"
  description                       = "CloudFront access to wildcard site prefixes"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_function" "root_redirect" {
  count = var.create_root_site ? 1 : 0

  name    = "${replace(var.domain, ".", "-")}-www-redirect"
  runtime = "cloudfront-js-2.0"
  publish = true
  code    = replace(file("${path.module}/functions/www-redirect.js"), "__ROOT_DOMAIN__", var.domain)
}

resource "aws_cloudfront_function" "wildcard_router" {
  count = var.create_wildcard_site ? 1 : 0

  name    = "${replace(var.domain, ".", "-")}-wildcard-router"
  runtime = "cloudfront-js-2.0"
  publish = true
  code    = replace(file("${path.module}/functions/wildcard-router.js"), "__ROOT_DOMAIN__", var.domain)
}

resource "aws_cloudfront_distribution" "root" {
  count = var.create_root_site ? 1 : 0

  enabled             = true
  comment             = "${var.domain} root site"
  default_root_object = "index.html"
  is_ipv6_enabled     = true
  price_class         = var.price_class
  aliases             = [var.domain, "www.${var.domain}"]

  origin {
    domain_name              = local.root_bucket_domain_name
    origin_id                = "s3-${local.root_bucket_id}"
    origin_access_control_id = aws_cloudfront_origin_access_control.root[0].id
  }

  default_cache_behavior {
    target_origin_id       = "s3-${local.root_bucket_id}"
    viewer_protocol_policy = "redirect-to-https"
    compress               = true
    allowed_methods        = ["GET", "HEAD", "OPTIONS"]
    cached_methods         = ["GET", "HEAD", "OPTIONS"]

    forwarded_values {
      query_string = true

      cookies {
        forward = "none"
      }
    }

    function_association {
      event_type   = "viewer-request"
      function_arn = aws_cloudfront_function.root_redirect[0].arn
    }
  }

  custom_error_response {
    error_code            = 404
    error_caching_min_ttl = 0
    response_code         = 404
    response_page_path    = "/404.html"
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate_validation.cloudfront.certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }

  tags = merge(local.common_tags, {
    Name = "${var.domain} root"
  })
}

resource "aws_cloudfront_distribution" "wildcard" {
  count = var.create_wildcard_site ? 1 : 0

  enabled         = true
  comment         = "Wildcard SPA sites for *.${var.domain}"
  is_ipv6_enabled = true
  price_class     = var.price_class
  aliases         = ["*.${var.domain}"]

  origin {
    domain_name              = local.wildcard_bucket_domain_name
    origin_id                = "s3-${local.wildcard_bucket_id}"
    origin_access_control_id = aws_cloudfront_origin_access_control.wildcard[0].id
  }

  default_cache_behavior {
    target_origin_id       = "s3-${local.wildcard_bucket_id}"
    viewer_protocol_policy = "redirect-to-https"
    compress               = true
    allowed_methods        = ["GET", "HEAD", "OPTIONS"]
    cached_methods         = ["GET", "HEAD", "OPTIONS"]

    forwarded_values {
      query_string = true

      cookies {
        forward = "none"
      }
    }

    function_association {
      event_type   = "viewer-request"
      function_arn = aws_cloudfront_function.wildcard_router[0].arn
    }
  }

  custom_error_response {
    error_code            = 403
    error_caching_min_ttl = 0
    response_code         = 404
    response_page_path    = "/404.html"
  }

  custom_error_response {
    error_code            = 404
    error_caching_min_ttl = 0
    response_code         = 404
    response_page_path    = "/404.html"
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate_validation.cloudfront.certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }

  tags = merge(local.common_tags, {
    Name = "${var.domain} wildcard sites"
  })
}
