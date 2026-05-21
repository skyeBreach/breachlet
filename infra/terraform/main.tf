# ==================================================================================================================== #
# Terraform - Provider and Backend
#
# AWS provider configuration and remote state backend.
# ==================================================================================================================== #
# Provider

terraform {
  required_version = ">= 1.7"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket         = "breachlet-terraform-state"
    key            = "preprod/terraform.tfstate"
    region         = "eu-west-2"
    encrypt        = true
    dynamodb_table = "breachlet-terraform-locks"
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      Environment = var.environment
      Project     = "breachlet"
      ManagedBy   = "terraform"
    }
  }
}

# ==================================================================================================================== #
# Locals

locals {
  name_prefix = "breachlet-${var.environment}"
}