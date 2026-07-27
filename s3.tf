data "aws_s3_bucket" "root" {
  count  = var.create_root_site && !var.create_root_bucket ? 1 : 0
  bucket = var.root_bucket_name
}

resource "aws_s3_bucket" "root" {
  count = var.create_root_site && var.create_root_bucket ? 1 : 0

  bucket        = local.root_bucket_name
  force_destroy = false

  tags = merge(local.common_tags, {
    Name = local.root_bucket_name
    Role = "root site content"
  })
}

resource "aws_s3_bucket_ownership_controls" "root" {
  count  = var.create_root_site ? 1 : 0
  bucket = local.root_bucket_id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "root" {
  count  = var.create_root_site ? 1 : 0
  bucket = local.root_bucket_id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "root" {
  count  = var.create_root_site ? 1 : 0
  bucket = local.root_bucket_id

  versioning_configuration {
    status = "Enabled"
  }
}

data "aws_s3_bucket" "wildcard" {
  count  = var.create_wildcard_site && !var.create_wildcard_bucket ? 1 : 0
  bucket = var.wildcard_bucket_name
}

resource "aws_s3_bucket" "wildcard" {
  count = var.create_wildcard_site && var.create_wildcard_bucket ? 1 : 0

  bucket        = local.wildcard_bucket_name
  force_destroy = false

  tags = merge(local.common_tags, {
    Name = local.wildcard_bucket_name
    Role = "wildcard site content"
  })
}

resource "aws_s3_bucket_ownership_controls" "wildcard" {
  bucket = local.wildcard_bucket_id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "wildcard" {
  bucket = local.wildcard_bucket_id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_versioning" "wildcard" {
  bucket = local.wildcard_bucket_id

  versioning_configuration {
    status = "Enabled"
  }
}
