moved {
  from = aws_s3_bucket_versioning.versioning_my-devsecops-bucket
  to   = aws_s3_bucket_versioning.versioning_my-devsecops-s3-bucket
}

moved {
  from = aws_s3_bucket_server_side_encryption_configuration.my-devsecops-bucket_encryption
  to   = aws_s3_bucket_server_side_encryption_configuration.my-devsecops-s3-bucket_encryption
}

moved {
  from = aws_s3_bucket_public_access_block.my-devsecops-bucket_public_access_block
  to   = aws_s3_bucket_public_access_block.my-devsecops-s3-bucket_public_access_block
}