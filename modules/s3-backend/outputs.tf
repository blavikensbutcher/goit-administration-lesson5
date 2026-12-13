output "bucket_url" {
  description = "S3 URI of the Terraform state bucket."
  value       = "s3://${aws_s3_bucket.state.id}"
}

output "dynamodb_table_name" {
  description = "Name of the DynamoDB state lock table."
  value       = aws_dynamodb_table.locks.name
}
