output "bucket_id" {
  value       = aws_s3_bucket.my-devsecops-s3-bucket.id
  description = "the name of the s3_bucket"

}

output "bucket_arn" {
  value       = aws_s3_bucket.my-devsecops-s3-bucket.arn
  description = "the arn of the s3_bucket"
}
output "bucket_region" {
  value       = aws_s3_bucket.my-devsecops-s3-bucket.region
  description = "the region of the s3_bucket"

}
output "kms_key_arn" {
  value       = aws_kms_key.terraform-state-kms-key.arn
  description = "the arn of the kms_key"

}
output "replica_bucket_name" {
  description = "Name of the disaster recovery S3 bucket"
  value       = aws_s3_bucket.my-devsecops-s3-replica-bucket.id
}

output "replica_bucket_arn" {
  description = "ARN of the disaster recovery S3 bucket"
  value       = aws_s3_bucket.my-devsecops-s3-replica-bucket.arn
}

output "replica_kms_key_arn" {
  description = "ARN of the Ireland KMS encryption key"
  value       = aws_kms_key.terraform-state-kms-replica-key.arn
}

output "replication_role_arn" {
  description = "ARN of the S3 replication IAM role"
  value       = aws_iam_role.s3_replication_role.arn
}