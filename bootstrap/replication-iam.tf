# IAM trust policy

data "aws_iam_policy_document" "s3_replication_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["s3.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}


# IAM replication role

resource "aws_iam_role" "s3_replication_role" {
  name = "terraform-state-replication-role"

  assume_role_policy = data.aws_iam_policy_document.s3_replication_assume_role.json

  tags = {
    Name        = var.replica-bucket-iam-role_name
    Environment = var.env_prefix
    ManagedBy   = "terraform"
  }
}


# IAM replication permissions

data "aws_iam_policy_document" "s3_replication_permissions" {

  # Source bucket permissions

  statement {
    sid    = "SourceBucketPermissions"
    effect = "Allow"

    actions = [
      "s3:ListBucket",
      "s3:GetReplicationConfiguration"
    ]

    resources = [
      aws_s3_bucket.my-devsecops-s3-bucket.arn
    ]
  }


  # Source object permissions

  statement {
    sid    = "SourceObjectPermissions"
    effect = "Allow"

    actions = [
      "s3:GetObjectVersionForReplication",
      "s3:GetObjectVersionAcl",
      "s3:GetObjectVersionTagging"
    ]

    resources = [
      "${aws_s3_bucket.my-devsecops-s3-bucket.arn}/lab/*"
    ]
  }


  # Destination object permissions

  statement {
    sid    = "DestinationObjectPermissions"
    effect = "Allow"

    actions = [
      "s3:ReplicateObject",
      "s3:ReplicateTags"
    ]

    resources = [
      "${aws_s3_bucket.my-devsecops-s3-replica-bucket.arn}/lab/*"
    ]
  }


  # London KMS permissions

  statement {
    sid    = "SourceKMSPermissions"
    effect = "Allow"

    actions = [
      "kms:Decrypt"
    ]

    resources = [
      aws_kms_key.terraform-state-kms-key.arn
    ]

    condition {
      test     = "StringEquals"
      variable = "kms:ViaService"
      values   = ["s3.eu-west-2.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "kms:EncryptionContext:aws:s3:arn"

      values = [
        aws_s3_bucket.my-devsecops-s3-bucket.arn,
        "${aws_s3_bucket.my-devsecops-s3-bucket.arn}/lab/*"
      ]
    }
  }


  # Ireland KMS permissions

  statement {
    sid    = "DestinationKMSPermissions"
    effect = "Allow"

    actions = [
      "kms:Encrypt",
      "kms:Decrypt"
    ]

    resources = [
      aws_kms_key.terraform-state-kms-replica-key.arn
    ]

    condition {
      test     = "StringEquals"
      variable = "kms:ViaService"
      values   = ["s3.eu-west-1.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "kms:EncryptionContext:aws:s3:arn"

      values = [
        aws_s3_bucket.my-devsecops-s3-replica-bucket.arn,
        "${aws_s3_bucket.my-devsecops-s3-replica-bucket.arn}/lab/*"
      ]
    }
  }
}


# Attach permissions policy to IAM role

resource "aws_iam_role_policy" "s3_replication_policy" {
  name = "terraform-state-replication-policy"

  role = aws_iam_role.s3_replication_role.id

  policy = data.aws_iam_policy_document.s3_replication_permissions.json
}