data "aws_caller_identity" "logging" {}

resource "aws_kms_key" "vpc_logging" {
  description             = "KMS key for VPC flow logs"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  is_enabled              = true

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "EnableIAMPermissions"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${data.aws_caller_identity.logging.account_id}:root"
        }
        Action   = "kms:*"
        Resource = "*"
      },
      {
        Sid    = "AllowCloudWatchLogsEncryption"
        Effect = "Allow"
        Principal = {
          Service = "logs.eu-west-2.amazonaws.com"
        }
        Action = [
          "kms:Encrypt",
          "kms:Decrypt",
          "kms:ReEncrypt*",
          "kms:GenerateDataKey*"
        ]
        Resource = "*"
        Condition = {
          ArnLike = {
            "kms:EncryptionContext:aws:logs:arn" = "arn:aws:logs:eu-west-2:${data.aws_caller_identity.logging.account_id}:log-group:/aws/vpc-flow-log/vpc-*"
          }
        }
      },
      {
        Sid    = "AllowCloudWatchLogsDescribeKey"
        Effect = "Allow"
        Principal = {
          Service = "logs.eu-west-2.amazonaws.com"
        }
        Action   = "kms:DescribeKey"
        Resource = "*"
      }
    ]
  })

  tags = {
    Environment = var.env_prefix
    Terraform   = "true"
  }
}

resource "aws_kms_alias" "vpc_logging" {
  name          = "alias/${var.env_prefix}-vpc-logging"
  target_key_id = aws_kms_key.vpc_logging.key_id
}
