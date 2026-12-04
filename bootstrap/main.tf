resource "aws_s3_bucket" "my-devsecops-s3-bucket" {
  bucket = var.bucket_name
  lifecycle {
    prevent_destroy = true
  }

  tags = {
    Name        = var.bucket_name
    Environment = var.env_prefix
    ManagedBy   = "terraform"
  }
}

resource "aws_s3_bucket_versioning" "versioning_my-devsecops-s3-bucket" {
  bucket = aws_s3_bucket.my-devsecops-s3-bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}
resource "aws_s3_bucket_server_side_encryption_configuration" "my-devsecops-s3-bucket_encryption" {

  bucket = aws_s3_bucket.my-devsecops-s3-bucket.id

  depends_on = [
    aws_kms_key_policy.terraform-state-kms-key-policy
  ]

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.terraform-state-kms-key.arn
    }

    bucket_key_enabled = true
    blocked_encryption_types = ["SSE-C"]
  }
}

resource "aws_s3_bucket_public_access_block" "my-devsecops-s3-bucket_public_access_block" {
  bucket = aws_s3_bucket.my-devsecops-s3-bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}


resource "aws_s3_bucket_notification" "my-devsecops-s3-bucket_notification" {
  bucket      = aws_s3_bucket.my-devsecops-s3-bucket.id
  eventbridge = true
}


resource "aws_s3_bucket_lifecycle_configuration" "versioning-bucket-config" {

  depends_on = [aws_s3_bucket_versioning.versioning_my-devsecops-s3-bucket]

  bucket = aws_s3_bucket.my-devsecops-s3-bucket.id

  rule {
    id = "config"

    filter {
      prefix = "lab/"
    }

    noncurrent_version_expiration {
      noncurrent_days           = 90
      newer_noncurrent_versions = 10
    }


    status = "Enabled"
  }
  rule {
    id = "abort-incomplete-uploads"

    filter {}



    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }

    status = "Enabled"
  }
}

resource "aws_s3_bucket_logging" "my-devsecops-s3-bucket" {
  bucket = aws_s3_bucket.my-devsecops-s3-bucket.id


  depends_on = [
    aws_s3_bucket_policy.allow_access_from_another_account
  ]

  target_bucket = aws_s3_bucket.my-devsecops-s3-logging-bucket.id
  target_prefix = "log/"
  target_object_key_format {
    partitioned_prefix {
      partition_date_source = "EventTime"
    }
  }
}

resource "aws_s3_bucket" "my-devsecops-s3-logging-bucket" {

  # checkov:skip=CKV_AWS_145:SSE-S3 required for S3 server access log delivery.
  # checkov:skip=CKV_AWS_144:Lab risk exception; regional access log replication not required.

  bucket = var.bucket_logging_name
  region = "eu-west-2"

  tags = {
    Name        = var.bucket_logging_name
    Environment = var.env_prefix
    ManagedBy   = "terraform"
  }
}
resource "aws_s3_bucket_versioning" "versioning_my-devsecops-s3-logging-bucket" {
  bucket = aws_s3_bucket.my-devsecops-s3-logging-bucket.id
  versioning_configuration {
    status = "Enabled"
  }
}
resource "aws_s3_bucket_server_side_encryption_configuration" "my-devsecops-s3-logging-bucket_encryption" {
  bucket = aws_s3_bucket.my-devsecops-s3-logging-bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
resource "aws_s3_bucket_public_access_block" "my-devsecops-s3-logging-bucket_public_access_block" {
  bucket = aws_s3_bucket.my-devsecops-s3-logging-bucket.id


  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "logging-bucket-config" {

  depends_on = [aws_s3_bucket_versioning.versioning_my-devsecops-s3-logging-bucket]

  bucket = aws_s3_bucket.my-devsecops-s3-logging-bucket.id

  rule {
    id = "config"

    filter {
      prefix = "log/"
    }
    expiration {
      days = 90
    }
    noncurrent_version_expiration {
      noncurrent_days = 30
    }


    status = "Enabled"
  }
  rule {
    id = "abort-incomplete-uploads"



    filter {}



    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }

    status = "Enabled"
  }
}

resource "aws_s3_bucket_notification" "my-devsecops-s3-logging-bucket_notification" {
  bucket      = aws_s3_bucket.my-devsecops-s3-logging-bucket.id
  eventbridge = true

}

resource "aws_s3_bucket_policy" "allow_access_from_another_account" {
  bucket = aws_s3_bucket.my-devsecops-s3-logging-bucket.id
  policy = data.aws_iam_policy_document.allow_access_from_another_account.json
}

data "aws_iam_policy_document" "allow_access_from_another_account" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["logging.s3.amazonaws.com"]
    }

    actions = [
      "s3:PutObject"
    ]

    resources = [
      "${aws_s3_bucket.my-devsecops-s3-logging-bucket.arn}/log/*"
    ]

    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"
      values   = [aws_s3_bucket.my-devsecops-s3-bucket.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }
}

