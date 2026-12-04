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