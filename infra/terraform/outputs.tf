output "landing_bucket" {
  value = aws_s3_bucket.landing.id
}

output "lake_bucket" {
  value = aws_s3_bucket.lake.id
}

output "uc_storage_role_arn" {
  value       = aws_iam_role.uc_storage.arn
  description = "Use this ARN when creating the Unity Catalog storage credential."
}
