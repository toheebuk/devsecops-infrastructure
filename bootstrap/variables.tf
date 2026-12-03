variable "bucket_name" {
  default = "my-devsecops-s3-bucket"
}
variable "replica-bucket_name" {
  default = "my-devsecops-s3-replica-bucket"
}
variable "env_prefix" {
  default = "lab"
}

variable "bucket_logging_name" {
  default = "my-devsecops-s3-logging-bucket"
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