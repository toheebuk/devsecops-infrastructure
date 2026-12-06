variable "cluster_name" {
  type = string
}

variable "iam_role_arn" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "env_prefix" {
  type = string
}

variable "worker_node_name" {
  type = string
}

variable "worker_node_role_arn" {
  type = string
}
