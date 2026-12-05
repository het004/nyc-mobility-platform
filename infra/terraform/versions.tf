terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Fill in bucket name from `terraform output` in infra/terraform/bootstrap, then run:
  #   terraform init -backend-config="bucket=<state_bucket>"
  backend "s3" {
    key            = "nyc-mobility/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "nyc-mobility-tf-lock"
    encrypt        = true
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      project = var.project
      env     = var.env
      managed = "terraform"
    }
  }
}
