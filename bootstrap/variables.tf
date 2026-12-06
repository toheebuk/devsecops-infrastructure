variable "bucket_name" {
  default = "my-devsecops-s3-bucket"
  description = "Name of  the state_bucket"
}
variable "replica-bucket_name" {
  default = "my-devsecops-s3-replica-bucket"
  description = "Name tag for the replica-bucket"
}
variable "env_prefix" {
  default = "lab"
  description = "Name tag for the env_prefix"
}

variable "bucket_logging_name" {
  default = "my-devsecops-s3-logging-bucket"
  description = "Name tag for the logging_bucket"
}
data "aws_caller_identity" "current" {}

variable "key_name" {
  type        = string
  description = "Name tag for the Terraform state KMS key"

}
variable "kms_admin_arn" {
  type        = string
  description = "ARN of the kms admin "
}
variable "kms_root_arn" {
  type        = string
  description = "ARN of the kms root "
}
variable "replica-key-name" {
  type        = string
  description = "Name tag for the Terraform state KMS key"

}
variable "replica-bucket-iam-role_name" {
  default = "terraform-state-replication-role"
}
variable "replica_logging_bucket_name" {
  type        = string
  description = "Name of the Ireland S3 access logging bucket"
}

