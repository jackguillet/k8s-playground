# Prerequisites

## Tools

Install the following tools (or run `./scripts/setup-tools.sh`):

| Tool | Version | Purpose |
|------|---------|---------|
| [Terraform](https://developer.hashicorp.com/terraform/install) | >= 1.5 | Infrastructure as Code |
| [kubectl](https://kubernetes.io/docs/tasks/tools/) | >= 1.29 | Kubernetes CLI |
| [Helm](https://helm.sh/docs/intro/install/) | >= 3.0 | Kubernetes package manager |
| [AWS CLI](https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html) | v2 | AWS management |
| [Docker](https://www.docker.com/products/docker-desktop/) | >= 24 | Container builds |

## AWS Account

1. Create an AWS account (or use existing)
2. Create an IAM user with `AdministratorAccess` (for learning; scope down for production)
3. Configure the AWS CLI:

```bash
aws configure
# AWS Access Key ID: <your-key>
# AWS Secret Access Key: <your-secret>
# Default region: us-east-1
# Output format: json
```

4. Verify access:

```bash
aws sts get-caller-identity
```

## Cost Awareness

Running the full stack costs ~$120-150/month:

| Resource | Monthly Cost |
|----------|-------------|
| EKS control plane | ~$73 |
| t3.medium node | ~$30 |
| Load Balancer (NLB) | ~$16 |
| EBS volumes | ~$5 |

**Tips to save money:**
- Scale nodes to 0 when not learning: `eksctl scale nodegroup --nodes 0 -n k8s-playground-nodes --cluster k8s-playground`
- Destroy the cluster between sessions: `./scripts/teardown.sh`
- The $200 AWS credits cover ~1.3 months of continuous use
