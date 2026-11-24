variable "aws_region" {
  description = "AWS region to create the EKS cluster in."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Lowercase name used for AWS resources and the ECR repository."
  type        = string
  default     = "project14-app"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{2,19}$", var.project_name))
    error_message = "project_name must be 3-20 lowercase letters, digits, or hyphens, and start with a letter."
  }
}

variable "kubernetes_version" {
  description = "EKS Kubernetes version supported in the selected region."
  type        = string
  default     = "1.34"
}

variable "cluster_endpoint_public_access_cidrs" {
  description = "Required IPv4 CIDR ranges allowed to reach the public EKS API endpoint; set this to your public IP in terraform.tfvars."
  type        = list(string)
}

variable "node_instance_type" {
  description = "EC2 instance type for the managed EKS worker nodes."
  type        = string
  default     = "t3.medium"
}

variable "node_desired_size" {
  description = "Desired number of worker nodes."
  type        = number
  default     = 2
}

variable "node_min_size" {
  description = "Minimum number of worker nodes."
  type        = number
  default     = 2
}

variable "node_max_size" {
  description = "Maximum number of worker nodes."
  type        = number
  default     = 3
}
