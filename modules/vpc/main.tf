module "my-app-vpc" {
  source  =  "git::https://github.com/terraform-aws-modules/terraform-aws-vpc.git?ref=de96717ffa9ef9315ea14687055c0d53f85db5c6"
  

  name = var.name
  azs = var.azs
  cidr = var.vpc_cidr_block
  private_subnets = var.private_subnets_cidr_blocks
  public_subnets  = var.public_subnets_cidr_blocks

  enable_nat_gateway = true
  enable_vpn_gateway = false
  enable_dns_hostnames = true
  single_nat_gateway = true

   public_subnet_tags = {
    "kubernetes.io/role/elb"                    = "1"
    "kubernetes.io/cluster/${var.cluster_name}" = "shared"
  }

  private_subnet_tags = {
    "kubernetes.io/role/internal-elb"           = "1"
    "kubernetes.io/cluster/${var.cluster_name}" = "shared"
  }
  

  tags = {
    Terraform = "true"
    Name = "${var.env_prefix}-vpc"
    Environment = var.env_prefix
  }

   
}

