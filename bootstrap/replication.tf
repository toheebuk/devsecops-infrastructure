

resource "aws_s3_bucket" "my-devsecops-s3-replica-bucket" {
  provider = aws.ireland
  bucket   = var.replica-bucket_name

  lifecycle {
    prevent_destroy = true
  }

  tags = {
    Name        = var.replica-bucket_name
    Environment = var.env_prefix
    ManagedBy   = "terraform"
  }
}



resource "aws_s3_bucket_versioning" "versioning_my-devsecops-s3-replica-bucket" {
  provider = aws.ireland
  bucket   = aws_s3_bucket.my-devsecops-s3-replica-bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}


resource "aws_s3_bucket_server_side_encryption_configuration" "my-devsecops-s3-replica-bucket_encryption" {
  provider = aws.ireland

  bucket = aws_s3_bucket.my-devsecops-s3-replica-bucket.id

  depends_on = [
    aws_kms_key_policy.terraform-state-kms-replica-key-policy
  ]

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.terraform-state-kms-replica-key.arn
    }

    bucket_key_enabled = true
    blocked_encryption_types = ["SSE-C"]
  }
}

resource "aws_s3_bucket_public_access_block" "my-devsecops-s3-replica-bucket_public_access_block" {
  provider = aws.ireland
  bucket   = aws_s3_bucket.my-devsecops-s3-replica-bucket.id


  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
resource "aws_s3_bucket_lifecycle_configuration" "versioning-replica-bucket-config" {
  provider = aws.ireland

  depends_on = [aws_s3_bucket_versioning.versioning_my-devsecops-s3-replica-bucket]

  bucket = aws_s3_bucket.my-devsecops-s3-replica-bucket.id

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
resource "aws_s3_bucket_replication_configuration" "terraform_state_replication" {
  provider = aws
  depends_on = [
    aws_s3_bucket_versioning.versioning_my-devsecops-s3-bucket,
    aws_s3_bucket_versioning.versioning_my-devsecops-s3-replica-bucket,
    aws_s3_bucket_server_side_encryption_configuration.my-devsecops-s3-bucket_encryption,
    aws_s3_bucket_server_side_encryption_configuration.my-devsecops-s3-replica-bucket_encryption,
    aws_iam_role_policy.s3_replication_policy
  ]

  role = aws_iam_role.s3_replication_role.arn

  bucket = aws_s3_bucket.my-devsecops-s3-bucket.id

  rule {
    id       = "terraform-state-cross-region-replication"
    priority = 1
    status   = "Enabled"

    filter {
      prefix = "lab/"
    }

    delete_marker_replication {
      status = "Disabled"
    }

    source_selection_criteria {
      sse_kms_encrypted_objects {
        status = "Enabled"
      }
    }

    destination {
      bucket = aws_s3_bucket.my-devsecops-s3-replica-bucket.arn

      storage_class = "STANDARD"

      encryption_configuration {
        replica_kms_key_id = aws_kms_key.terraform-state-kms-replica-key.arn
      }
    }
  }
}
resource "aws_s3_bucket_notification" "replica_bucket_notification" {
  provider = aws.ireland

  bucket      = aws_s3_bucket.my-devsecops-s3-replica-bucket.id
  eventbridge = true
}

# Ireland logging bucket

resource "aws_s3_bucket" "my-devsecops-s3-replica-logging-bucket" {

  # checkov:skip=CKV_AWS_145:SSE-S3 required for S3 server access log delivery.
  # checkov:skip=CKV_AWS_144:Lab risk exception; regional access log replication not required.

  provider = aws.ireland
  bucket   = var.replica_logging_bucket_name

  tags = {
    Name        = var.replica_logging_bucket_name
    Environment = var.env_prefix
    ManagedBy   = "terraform"
  }
}

# Bucket versioning

resource "aws_s3_bucket_versioning" "replica_logging_versioning" {
  provider = aws.ireland

  bucket = aws_s3_bucket.my-devsecops-s3-replica-logging-bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}


# Public access protection

resource "aws_s3_bucket_public_access_block" "replica_logging_public_access" {
  provider = aws.ireland

  bucket = aws_s3_bucket.my-devsecops-s3-replica-logging-bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}


# Server-side encryption

resource "aws_s3_bucket_server_side_encryption_configuration" "replica_logging_encryption" {
  provider = aws.ireland

  bucket = aws_s3_bucket.my-devsecops-s3-replica-logging-bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}


# Lifecycle configuration

resource "aws_s3_bucket_lifecycle_configuration" "replica_logging_lifecycle" {
  provider = aws.ireland

  depends_on = [
    aws_s3_bucket_versioning.replica_logging_versioning
  ]

  bucket = aws_s3_bucket.my-devsecops-s3-replica-logging-bucket.id

  rule {
    id     = "log-retention"
    status = "Enabled"

    filter {
      prefix = "log/"
    }

    expiration {
      days = 90
    }

    noncurrent_version_expiration {
      noncurrent_days = 30
    }
  }

  rule {
    id     = "abort-incomplete-uploads"
    status = "Enabled"

    filter {}

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}


# EventBridge notifications

resource "aws_s3_bucket_notification" "replica_logging_notification" {
  provider = aws.ireland

  bucket      = aws_s3_bucket.my-devsecops-s3-replica-logging-bucket.id
  eventbridge = true
}


# Log delivery policy document

data "aws_iam_policy_document" "replica_log_delivery" {
  statement {
    sid    = "AllowS3LogDelivery"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["logging.s3.amazonaws.com"]
    }

    actions = [
      "s3:PutObject"
    ]

    resources = [
      "${aws_s3_bucket.my-devsecops-s3-replica-logging-bucket.arn}/log/*"
    ]

    condition {
      test     = "ArnLike"
      variable = "aws:SourceArn"

      values = [
        aws_s3_bucket.my-devsecops-s3-replica-bucket.arn
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"

      values = [
        data.aws_caller_identity.current.account_id
      ]
    }
  }
}


# Attach logging bucket policy

resource "aws_s3_bucket_policy" "replica_log_delivery_policy" {
  provider = aws.ireland

  bucket = aws_s3_bucket.my-devsecops-s3-replica-logging-bucket.id

  policy = data.aws_iam_policy_document.replica_log_delivery.json
}


# Enable access logging on replica state bucket

resource "aws_s3_bucket_logging" "replica_bucket_logging" {
  provider = aws.ireland

  depends_on = [
    aws_s3_bucket_policy.replica_log_delivery_policy,
    aws_s3_bucket_server_side_encryption_configuration.replica_logging_encryption,
    aws_s3_bucket_public_access_block.replica_logging_public_access
  ]

  bucket = aws_s3_bucket.my-devsecops-s3-replica-bucket.id

  target_bucket = aws_s3_bucket.my-devsecops-s3-replica-logging-bucket.id
  target_prefix = "log/"

  target_object_key_format {
    partitioned_prefix {
      partition_date_source = "EventTime"
    }
  }
}
