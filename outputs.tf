output "ecr_repository_url" {
  description = "URL to push Docker images"
  value       = aws_ecr_repository.app_repo.repository_url
}

output "lambda_function_url" {
  description = "The public HTTPS URL of your Next.js application!"
  value       = aws_lambda_function_url.app_url.function_url
}
