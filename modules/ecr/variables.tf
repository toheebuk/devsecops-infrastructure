variable "repository_name" {
  type = string
  default = null
}

variable "repository_read_write_access_arns" {
  type = list(string)
}

variable "repository_encryption_type" {
  type = string
  default = "KMS"
}

variable "env_prefix" {
  type = string
}
