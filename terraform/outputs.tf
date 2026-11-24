output "cluster_name" {
  description = "Name of the EKS cluster."
  value       = aws_eks_cluster.main.name
}

output "aws_region" {
  description = "AWS region used for this deployment."
  value       = var.aws_region
}

output "ecr_repository_url" {
  description = "URI of the ECR repository for the application image."
  value       = aws_ecr_repository.app.repository_url
}

output "cluster_endpoint" {
  description = "Public API endpoint for the EKS cluster."
  value       = aws_eks_cluster.main.endpoint
}
