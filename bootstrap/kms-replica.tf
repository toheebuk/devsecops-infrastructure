

resource "aws_kms_key" "terraform-state-kms-replica-key" {
  provider                 = aws.ireland
  description              = "Terraform state encryption replica key"
  enable_key_rotation      = true
  deletion_window_in_days  = 30
  customer_master_key_spec = "SYMMETRIC_DEFAULT"
  key_usage                = "ENCRYPT_DECRYPT"
  lifecycle {
    prevent_destroy = true
  }
  tags = {
    Name        = var.replica-key-name
    Environment = var.env_prefix
    ManagedBy   = "terraform"
  }
}


resource "aws_kms_alias" "terraform-state-kms-replica-key" {
  provider      = aws.ireland
  name          = "alias/terraform-state"
  target_key_id = aws_kms_key.terraform-state-kms-replica-key.key_id
}


resource "aws_kms_key_policy" "terraform-state-kms-replica-key-policy" {
  provider = aws.ireland
  key_id   = aws_kms_key.terraform-state-kms-replica-key.key_id

  policy = jsonencode({
    Id      = "terraform-state-key-policy"
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "EnableIAMUserPermissions"
        Effect = "Allow"
        Action = "kms:*"

        Principal = {
          AWS = var.kms_root_arn
        }

        Resource = "*"
      },
      {
        Sid    = "AllowKeyAdministration"
        Effect = "Allow"

        Principal = {
          AWS = var.kms_admin_arn
        }

        Action = [
          "kms:DescribeKey",
          "kms:GetKeyPolicy",
          "kms:PutKeyPolicy",
          "kms:EnableKeyRotation",
          "kms:GetKeyRotationStatus",
          "kms:ListResourceTags",
          "kms:TagResource",
          "kms:UntagResource"
        ]

        Resource = "*"
      }
    ]
  })
}