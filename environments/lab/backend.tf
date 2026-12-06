
terraform {
  required_version = ">= 1.11"
  backend "s3" {
    bucket       = "my-devsecops-s3-bucket"
    key          = "lab/terraform.tfstate"
    region       = "eu-west-2"
    encrypt      = true
    use_lockfile = false 
    kms_key_id   = "arn:aws:kms:eu-west-2:212611343375:key/d09cbafe-7742-4ddf-baa8-bc8f295350dd"
  }
} 