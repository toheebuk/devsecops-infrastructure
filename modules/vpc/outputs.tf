output "vpc_id" {
  value = module.my-app-vpc.vpc_id
}

output "private_subnets" {
  value = module.my-app-vpc.private_subnets
}

output "public_subnets" {
  value = module.my-app-vpc.public_subnets
}

output "vpc_cidr_block" {
  value = module.my-app-vpc.vpc_cidr_block
}
