# Cluster Provisioning

## Plan

Review what Terraform will create:

```bash
cd terraform
terraform plan
```

Expected resources (~15):
- 1 VPC + 2 subnets + internet gateway + route table
- EKS cluster + 2 IAM roles + security group + OIDC provider
- 1 managed node group
- 2 ECR repositories + lifecycle policies

## Apply

```bash
terraform apply
```

This takes ~10-15 minutes (EKS cluster creation is the bottleneck).

## Configure kubectl

```bash
# The exact command is in terraform output
aws eks update-kubeconfig --name k8s-playground --region us-east-1
```

## Verify

```bash
# Cluster is reachable
kubectl cluster-info

# Node is Ready
kubectl get nodes

# System pods are running
kubectl get pods -n kube-system

# ECR repos exist
aws ecr describe-repositories --query 'repositories[].repositoryName'
```

## Useful Commands

```bash
# See all terraform outputs
terraform output

# Scale nodes to 0 (save money when idle)
eksctl scale nodegroup --nodes 0 -n k8s-playground-nodes --cluster k8s-playground

# Scale back up
eksctl scale nodegroup --nodes 1 -n k8s-playground-nodes --cluster k8s-playground
```
