output "region" {
  description = "AWS region"
  value       = var.region
}

output "cluster_name" {
  description = "EKS cluster name"
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "EKS cluster API endpoint"
  value       = module.eks.cluster_endpoint
}

output "kubeconfig_command" {
  description = "Command to configure kubectl"
  value       = "aws eks update-kubeconfig --name ${module.eks.cluster_name} --region ${var.region}"
}

output "ecr_wing_check_url" {
  description = "ECR repository URL for wing-check"
  value       = module.ecr.wing_check_url
}

output "ecr_metrics_demo_url" {
  description = "ECR repository URL for metrics-demo"
  value       = module.ecr.metrics_demo_url
}
