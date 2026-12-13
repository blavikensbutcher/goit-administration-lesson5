output "state_bucket_url" {
  description = "S3 URI of the Terraform state bucket."
  value       = module.s3_backend.bucket_url
}

output "dynamodb_table_name" {
  description = "Name of the DynamoDB state lock table."
  value       = module.s3_backend.dynamodb_table_name
}

output "vpc_id" {
  description = "ID of the lesson VPC."
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the three public subnets."
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the three private subnets."
  value       = module.vpc.private_subnet_ids
}

output "ecr_repository_url" {
  description = "URL of the private ECR repository."
  value       = module.ecr.repository_url
}
