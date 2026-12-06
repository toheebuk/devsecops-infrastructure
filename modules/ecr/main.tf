module "ecr" {
  source = "git::https://github.com/terraform-aws-modules/terraform-aws-ecr.git?ref=f05e615fa452e813935986295e7770f8fa96948b"

  repository_name                   = coalesce(var.repository_name, "${var.env_prefix}-private-repo")
  repository_type                   = "private"
  repository_image_tag_mutability   = "IMMUTABLE"
  repository_image_scan_on_push     = true
  repository_encryption_type        = var.repository_encryption_type
  repository_kms_key                = aws_kms_key.ecr.arn
  repository_read_write_access_arns = var.repository_read_write_access_arns
  create_repository_policy          = true
  create_lifecycle_policy           = true

  repository_lifecycle_policy = jsonencode({
    rules = [{
      rulePriority = 1
      description  = "Keep the latest 30 version-tagged images"
      selection = {
        tagStatus     = "tagged"
        tagPrefixList = ["v"]
        countType     = "imageCountMoreThan"
        countNumber   = 30
      }
      action = { type = "expire" }
    }]
  })

  tags = {
    Terraform   = "true"
    Environment = var.env_prefix
  }
}
