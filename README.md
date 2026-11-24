# Project 14: App Deployment using EKS

This project builds a small NGINX web app, pushes its container image to Amazon ECR, provisions an Amazon EKS cluster with Terraform, and exposes the app with a public Kubernetes `LoadBalancer` Service.

## What gets created

- A VPC with two public subnets across Availability Zones
- An EKS control plane and managed EC2 worker group
- An ECR repository with image scanning and a 10-image retention policy
- A two-replica web deployment and a public load balancer

The worker nodes run in public subnets to keep this learning deployment simple and avoid NAT Gateway charges. For production, use private worker subnets, controlled egress, and a restricted cluster API endpoint.

## Prerequisites

- An AWS account with permissions to create EKS, EC2/VPC, IAM, and ECR resources
- AWS CLI configured with an IAM role or another secure credential method (`aws sts get-caller-identity` should succeed)
- Terraform 1.6 or later
- Docker Desktop and `kubectl`
- An AWS region with EKS available and at least two Availability Zones

Do not put AWS credentials in this repository. This deployment creates billable resources; review the Terraform plan and destroy the stack when finished.

## 1. Provision AWS resources

Run these commands from the repository root in PowerShell. Before applying, restrict the cluster API to your current public IP by creating `terraform/terraform.tfvars`:

```hcl
cluster_endpoint_public_access_cidrs = ["YOUR_PUBLIC_IP/32"]
```

`terraform/terraform.tfvars` is excluded from Git. Set `aws_region` there if you are not using `us-east-1`.

```powershell
terraform -chdir=terraform init
terraform -chdir=terraform plan
terraform -chdir=terraform apply
```

Check that the selected region supports the configured EKS Kubernetes version; if necessary, set `kubernetes_version` in `terraform/terraform.tfvars`.

## 2. Build and push the app image

Return to the project root and use the Terraform outputs:

```powershell
$Region = terraform -chdir=terraform output -raw aws_region
$EcrUri = terraform -chdir=terraform output -raw ecr_repository_url
aws ecr get-login-password --region $Region | docker login --username AWS --password-stdin (($EcrUri -split '/')[0])
docker build -t project14-web:latest .
docker tag project14-web:latest "${EcrUri}:latest"
docker push "${EcrUri}:latest"
```

## 3. Deploy to EKS and get the public URL

```powershell
aws eks update-kubeconfig --region $Region --name (terraform -chdir=terraform output -raw cluster_name)
$Image = "${EcrUri}:latest"
$Manifest = (Get-Content .\k8s\deployment.yaml -Raw).Replace("__ECR_IMAGE__", $Image)
Set-Content -Path .\k8s\deployment.rendered.yaml -Value $Manifest
kubectl apply -f .\k8s\deployment.rendered.yaml
kubectl rollout status deployment/project14-web --timeout=5m
kubectl get service project14-web --watch
```

Wait for the `EXTERNAL-IP` column to show a hostname, then open `http://<hostname>` in a browser. The rendered manifest is ignored by Git.

For the deliverable, take a screenshot of the running page in the browser. You can also capture the public endpoint with `kubectl get service project14-web`.

## 4. Clean up

Delete the Kubernetes Service first so AWS can remove its load balancer, then destroy the Terraform resources:

```powershell
kubectl delete -f .\k8s\deployment.rendered.yaml
terraform -chdir=terraform destroy
```

Terraform state contains infrastructure metadata. Keep it private and do not commit it.
