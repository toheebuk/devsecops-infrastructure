variable "name" {
  type = string
}

variable "azs" {
  type = list(string)
}

variable "vpc_cidr_block" {
  type = string
}

variable "private_subnets_cidr_blocks" {
  type = list(string)
}

variable "public_subnets_cidr_blocks" {
  type = list(string)
}

variable "env_prefix" {
  type = string
}

variable "cluster_name" {
  type = string
}
