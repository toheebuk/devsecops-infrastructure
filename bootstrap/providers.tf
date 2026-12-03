provider "aws" {
  region = "eu-west-2"
  default_tags {
    tags = {
      Project     = "devsecops-project"
      Environment = var.env_prefix
      Managed_by  = "terraform"
    }

  }
}
