output "repository_url" {
  description = "URL of the private ECR repository."
  value       = aws_ecr_repository.this.repository_url
}
