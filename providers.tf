terraform {
  required_version = ">= 1.0.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.30"
    }
  }
  backend "s3" {
    bucket       = "demo-pdpredi"
    key          = "autoscaling/Ec2/terraform.tfstate"
    region       = "ap-south-2"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = var.aws_region
  #   default_tags {
  #     tags = {
  #       ManagedBy   = "Terraform"
  #       Environment = "Testing"
  #       App         = "autoscaling-application"
  #     }
  #   }
}