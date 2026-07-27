data "aws_iam_policy_document" "root_cloudfront_read" {
  count = var.create_root_site ? 1 : 0

  statement {
    sid    = "AllowRootCloudFrontRead"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    actions   = ["s3:GetObject"]
    resources = ["${local.root_bucket_arn}/*"]

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.root[0].arn]
    }
  }
}

resource "aws_s3_bucket_policy" "root" {
  count  = var.create_root_site ? 1 : 0
  bucket = local.root_bucket_id
  policy = data.aws_iam_policy_document.root_cloudfront_read[0].json
}

data "aws_iam_policy_document" "wildcard_cloudfront_read" {
  count = var.create_wildcard_site ? 1 : 0

  statement {
    sid    = "AllowWildcardCloudFrontRead"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    actions   = ["s3:GetObject"]
    resources = ["${local.wildcard_bucket_arn}/*"]

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.wildcard[0].arn]
    }
  }
}

resource "aws_s3_bucket_policy" "wildcard" {
  count  = var.create_wildcard_site ? 1 : 0
  bucket = local.wildcard_bucket_id
  policy = data.aws_iam_policy_document.wildcard_cloudfront_read[0].json
}
