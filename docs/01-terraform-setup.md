# Terraform Setup

## Project Structure

```
terraform/
├── providers.tf              # AWS provider config
├── variables.tf              # Input variables with defaults
├── outputs.tf                # Useful outputs (cluster endpoint, ECR URLs)
├── main.tf                   # Wires modules together
├── terraform.tfvars.example  # Copy to terraform.tfvars
│
└── modules/
    ├── vpc/    # VPC, 2 public subnets, internet gateway
    ├── eks/    # EKS cluster, IAM roles, managed node group
    └── ecr/    # Container registries for wing-check + metrics-demo
```

## Configuration

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` if you want to change defaults (region, instance type, etc.).

## Architecture Decisions

### Public subnets only (no NAT Gateway)

Worker nodes run in public subnets with public IPs. This saves ~$32/month on a NAT Gateway. Acceptable for a learning environment; production would use private subnets + NAT.

### Local Terraform state

State is stored locally in `terraform.tfstate`. Fine for a solo project. For teams, you'd use an S3 backend with DynamoDB locking.

### OIDC provider

An OpenID Connect provider is created for the EKS cluster. This enables IAM Roles for Service Accounts (IRSA) — pods can assume IAM roles without storing credentials.

## Initialize

```bash
terraform init
```

This downloads the AWS provider and sets up the module structure.
