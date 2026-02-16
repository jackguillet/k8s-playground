output "wing_check_url" {
  description = "ECR repository URL for wing-check"
  value       = aws_ecr_repository.wing_check.repository_url
}

output "metrics_demo_url" {
  description = "ECR repository URL for metrics-demo"
  value       = aws_ecr_repository.metrics_demo.repository_url
}
