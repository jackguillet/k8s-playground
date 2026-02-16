# K8s Playground

Kubernetes learning playground on AWS EKS with Prometheus + Grafana monitoring. Deploys the [wing-check](https://github.com/jackguillet/wing-check) app and a small metrics demo app.

## Architecture

- **AWS EKS** (v1.29) with 1x `t3.medium` node
- **Public subnets only** (no NAT gateway — saves ~$32/month)
- **ECR** for container images
- **NGINX Ingress Controller** for external access
- **kube-prometheus-stack** for monitoring (Prometheus, Grafana, AlertManager)

## Cost

~$120-150/month running. Scale nodes to 0 when idle: `eksctl scale nodegroup --nodes 0 -n <nodegroup> --cluster k8s-playground`

## Quick Start

```bash
# 1. Install prerequisites
./scripts/setup-tools.sh

# 2. Provision infrastructure
cd terraform
cp terraform.tfvars.example terraform.tfvars  # edit with your values
terraform init && terraform apply

# 3. Configure kubectl
aws eks update-kubeconfig --name k8s-playground --region us-east-1

# 4. Deploy apps
./scripts/deploy-app.sh

# 5. Deploy monitoring
./scripts/deploy-monitoring.sh

# 6. Access Grafana
./scripts/port-forward.sh
```

## Docs

Step-by-step guides in [`docs/`](docs/):

0. [Prerequisites](docs/00-prerequisites.md)
1. [Terraform Setup](docs/01-terraform-setup.md)
2. [Cluster Provisioning](docs/02-cluster-provisioning.md)
3. [App Deployment](docs/03-app-deployment.md)
4. [Monitoring Stack](docs/04-monitoring-stack.md)
5. [Custom Dashboards](docs/05-custom-dashboards.md)
6. [Teardown](docs/06-teardown.md)

## Teardown

```bash
./scripts/teardown.sh
```
