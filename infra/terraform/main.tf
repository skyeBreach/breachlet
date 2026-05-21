# ==================================================================================================================== #
# Terraform - Provider and Backend
#
# AWS provider configuration and remote state backend. All infrastructure is
# composed from modules defined in modules/.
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

# ==================================================================================================================== #
# VPC

module "vpc" {
  source = "./modules/vpc"

  name_prefix = local.name_prefix
  cidr_block  = "10.0.0.0/16"
}

# ==================================================================================================================== #
# Security Groups

module "security_groups" {
  source = "./modules/security_groups"

  name_prefix      = local.name_prefix
  vpc_id           = module.vpc.vpc_id
  bastion_ssh_cidrs = var.bastion_ssh_cidrs
}

# ==================================================================================================================== #
# Application Load Balancer

module "alb" {
  source = "./modules/alb"

  name_prefix       = local.name_prefix
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  alb_sg_id         = module.security_groups.alb_sg_id
}

# ==================================================================================================================== #
# RDS

module "rds" {
  source = "./modules/rds"

  name_prefix       = local.name_prefix
  private_subnet_ids = module.vpc.private_subnet_ids
  security_group_ids = [module.security_groups.rds_sg_id]
  db_name            = var.db_name
  username           = var.db_username
  password           = var.db_password
  instance_class     = var.db_instance_class
}

# ==================================================================================================================== #
# ECS

module "ecs" {
  source = "./modules/ecs"

  name_prefix        = local.name_prefix
  private_subnet_ids = module.vpc.private_subnet_ids
  ecs_sg_id          = module.security_groups.ecs_sg_id
  region             = var.region

  db_address        = module.rds.address
  db_name           = var.db_name
  db_username       = var.db_username
  db_password       = var.db_password
  db_max_connections = var.db_max_connections
  db_min_connections = var.db_min_connections

  target_group_arn  = module.alb.target_group_arn
  http_listener_arn = module.alb.http_listener_arn

  cpu    = var.ecs_cpu
  memory = var.ecs_memory
}

# ==================================================================================================================== #
# Bastion

module "bastion" {
  source = "./modules/bastion"

  name_prefix      = local.name_prefix
  public_subnet_id = module.vpc.public_subnet_ids[0]
  bastion_sg_id    = module.security_groups.bastion_sg_id
  instance_type    = var.bastion_instance_type
  ssh_public_key   = var.bastion_ssh_public_key
}