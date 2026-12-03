output "vpc_id" {
  value = module.my-app-vpc.vpc_id
  description = "The ID of the VPC"
}
output "private_subnets" {
    value = module.my-app-vpc.private_subnets
    description = "List of IDs of private subnets"
  }
  output "public_subnets" {
    value = module.my-app-vpc.public_subnets
     description = "List of IDs of public subnets"
  }
  
  
output "vpc_cidr_block" {
  value       = module.my-app-vpc.vpc_cidr_block
  description = "The CIDR block of the VPC"

}
  