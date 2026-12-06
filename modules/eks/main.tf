module "eks" {
  source = "git::https://github.com/terraform-aws-modules/terraform-aws-eks.git?ref=25c846a384bc66d16cc801d2f851431deb38de5d"

  name               = var.cluster_name
  kubernetes_version = "1.35"

  create_iam_role = false
  iam_role_arn    = var.iam_role_arn
  vpc_id          = var.vpc_id
  subnet_ids      = var.subnet_ids

  endpoint_private_access = true
  endpoint_public_access  = false

  # Lab administrator access; verify the execution identity before applying.
  enable_cluster_creator_admin_permissions = true
  enable_irsa                              = true

  enabled_log_types = ["api", "audit", "authenticator", "controllerManager", "scheduler"]
  create_cloudwatch_log_group            = true
  cloudwatch_log_group_retention_in_days = 365
  cloudwatch_log_group_kms_key_id         = aws_kms_key.eks_logging.arn

  addons = {
    coredns = {}
    eks-pod-identity-agent = { before_compute = true }
    kube-proxy = {}
    vpc-cni = { before_compute = true }
  }

  eks_managed_node_groups = {
    workers = {
      name            = var.worker_node_name
      subnet_ids      = var.subnet_ids
      create_iam_role = false
      iam_role_arn    = var.worker_node_role_arn
      ami_type        = "AL2023_x86_64_STANDARD"
      instance_types  = ["t3.medium"]
      capacity_type   = "ON_DEMAND"
      min_size        = 2
      desired_size    = 2
      max_size        = 4

      block_device_mappings = {
        root = {
          device_name = "/dev/xvda"
          ebs = {
            volume_size           = 30
            volume_type           = "gp3"
            encrypted             = true
            delete_on_termination = true
          }
        }
      }

      metadata_options = {
        http_endpoint               = "enabled"
        http_tokens                 = "required"
        http_put_response_hop_limit = 1
      }

      tags = {
        Environment = var.env_prefix
        Terraform   = "true"
      }
    }
  }

  tags = {
    Environment = var.env_prefix
    Terraform   = "true"
    Project     = "devsecops-project"
  }
}
