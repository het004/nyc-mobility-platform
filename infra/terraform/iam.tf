# IAM role that Unity Catalog assumes to read/write the lake and read the landing zone.
# Register it in Databricks as a storage credential (see docs/runbook/week1-setup.md).

locals {
  uc_role_name = "${local.prefix}-uc-storage-access"
  uc_role_arn  = "arn:aws:iam::${local.account_id}:role/${local.uc_role_name}"
}

data "aws_iam_policy_document" "uc_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = concat([var.databricks_uc_master_role_arn], var.enable_self_assume ? [local.uc_role_arn] : [])
    }

    condition {
      test     = "StringEquals"
      variable = "sts:ExternalId"
      values   = [var.uc_external_id]
    }
  }
}

resource "aws_iam_role" "uc_storage" {
  name               = local.uc_role_name
  assume_role_policy = data.aws_iam_policy_document.uc_trust.json
}

data "aws_iam_policy_document" "uc_storage" {
  statement {
    sid       = "LakeReadWrite"
    effect    = "Allow"
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject", "s3:GetObjectVersion"]
    resources = ["${aws_s3_bucket.lake.arn}/*"]
  }

  statement {
    sid       = "LandingRead"
    effect    = "Allow"
    actions   = ["s3:GetObject", "s3:GetObjectVersion"]
    resources = ["${aws_s3_bucket.landing.arn}/*"]
  }

  statement {
    sid       = "ListBuckets"
    effect    = "Allow"
    actions   = ["s3:ListBucket", "s3:GetBucketLocation"]
    resources = [aws_s3_bucket.lake.arn, aws_s3_bucket.landing.arn]
  }

  dynamic "statement" {
    for_each = var.enable_self_assume ? [1] : []
    content {
      sid       = "SelfAssume"
      effect    = "Allow"
      actions   = ["sts:AssumeRole"]
      resources = [local.uc_role_arn]
    }
  }
}

resource "aws_iam_role_policy" "uc_storage" {
  name   = "${local.prefix}-uc-storage-access"
  role   = aws_iam_role.uc_storage.id
  policy = data.aws_iam_policy_document.uc_storage.json
}
