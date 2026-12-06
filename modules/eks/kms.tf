data "aws_caller_identity" "logging" {}

resource "aws_kms_key" "eks_logging" {
  description             = "KMS key for EKS CloudWatch logs"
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
          ArnEquals = {
            "kms:EncryptionContext:aws:logs:arn" = "arn:aws:logs:eu-west-2:${data.aws_caller_identity.logging.account_id}:log-group:/aws/eks/${var.cluster_name}/cluster"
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

resource "aws_kms_alias" "eks_logging" {
  name          = "alias/${var.env_prefix}-eks-logging"
  target_key_id = aws_kms_key.eks_logging.key_id
}
