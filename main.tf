provider "aws" {
  region              = "us-east-1"
  allowed_account_ids = ["703697786238"]
}

module "s3_backend" {
  source      = "./modules/s3-backend"
  bucket_name = var.state_bucket_name
  table_name  = "terraform-locks-${var.student_slug}"
}

module "vpc" {
  source             = "./modules/vpc"
  vpc_name           = "lesson-5-vpc-${var.student_slug}"
  vpc_cidr_block     = "10.0.0.0/16"
  public_subnets     = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  private_subnets    = ["10.0.4.0/24", "10.0.5.0/24", "10.0.6.0/24"]
  availability_zones = ["us-east-1a", "us-east-1b", "us-east-1c"]
}

module "ecr" {
  source       = "./modules/ecr"
  ecr_name     = "lesson-5-ecr-${var.student_slug}"
  scan_on_push = true
}
