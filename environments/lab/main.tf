module "my-app-vpc" {
  source                      = "../../modules/vpc"
  name                        = var.name
  vpc_cidr_block              = var.vpc_cidr_block
  private_subnets_cidr_blocks = var.private_subnets_cidr_blocks
  public_subnets_cidr_blocks  = var.public_subnets_cidr_blocks
  env_prefix                  = var.env_prefix
  cluster_name                = var.cluster_name
  azs                         = var.azs
}


module "ecr" {
  source                            = "../../modules/ecr"
  repository_name                   = var.repository_name
  repository_read_write_access_arns = var.repository_read_write_access_arns
  env_prefix                        = var.env_prefix

}

module "iam" {
  source               = "../../modules/iam"
  cluster_role_name    = var.cluster_role_name
  node_group_role_name = var.node_group_role_name
}

module "eks" {
  source               = "../../modules/eks"
  cluster_name         = var.cluster_name
  iam_role_arn         = module.iam.cluster_role_arn
  vpc_id               = module.my-app-vpc.vpc_id
  subnet_ids           = module.my-app-vpc.private_subnets
  env_prefix           = var.env_prefix
  worker_node_name     = var.worker_node_name
  worker_node_role_arn = module.iam.worker_node_role_arn

}




