data "aws_caller_identity" "current" {}

locals {
  prefix         = "${var.project}-${var.env}"
  account_id     = data.aws_caller_identity.current.account_id
  landing_bucket = "${local.prefix}-landing-${local.account_id}"
  lake_bucket    = "${local.prefix}-lake-${local.account_id}"
}

# Landing zone: raw files exactly as pulled from sources, by source and date.
resource "aws_s3_bucket" "landing" {
  bucket = local.landing_bucket
}

# Lake: Delta tables for bronze / silver / gold (managed by Unity Catalog).
resource "aws_s3_bucket" "lake" {
  bucket = local.lake_bucket
}

locals {
  buckets = {
    landing = aws_s3_bucket.landing.id
    lake    = aws_s3_bucket.lake.id
  }
}

resource "aws_s3_bucket_versioning" "this" {
  for_each = local.buckets
  bucket   = each.value
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  for_each = local.buckets
  bucket   = each.value
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "this" {
  for_each                = local.buckets
  bucket                  = each.value
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Keep storage cost down: expire old object versions and abandoned multipart uploads.
resource "aws_s3_bucket_lifecycle_configuration" "this" {
  for_each = local.buckets
  bucket   = each.value

  rule {
    id     = "expire-noncurrent-and-abort-multipart"
    status = "Enabled"

    filter {}

    noncurrent_version_expiration {
      noncurrent_days = 30
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}
