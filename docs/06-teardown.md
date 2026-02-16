# Teardown

## Quick Teardown

```bash
./scripts/teardown.sh
```

This runs the full teardown in the correct order. You'll be prompted to confirm.

## Manual Step-by-Step

If the script fails partway through, run the remaining steps manually:

### 1. Uninstall Helm charts

```bash
# Monitoring (releases PVCs)
helm uninstall kube-prometheus-stack -n monitoring

# Ingress controller (releases the NLB — must happen before VPC destruction)
helm uninstall ingress-nginx -n ingress-nginx
```

**Wait 1-2 minutes** for the NLB to be fully released by AWS.

### 2. Delete namespaces

```bash
kubectl delete namespace wing-check-apps
kubectl delete namespace monitoring
kubectl delete namespace ingress-nginx
```

### 3. Destroy Terraform resources

```bash
cd terraform
terraform destroy
```

## Troubleshooting

### `terraform destroy` hangs on VPC deletion

This usually means a Load Balancer or ENI still exists in the VPC. Check:

```bash
# Find orphaned load balancers
aws elbv2 describe-load-balancers --query 'LoadBalancers[?VpcId==`<vpc-id>`]'

# Delete manually if needed
aws elbv2 delete-load-balancer --load-balancer-arn <arn>
```

### Namespace stuck in "Terminating"

Force-delete by removing finalizers:

```bash
kubectl get namespace <name> -o json | \
  jq '.spec.finalizers = []' | \
  kubectl replace --raw "/api/v1/namespaces/<name>/finalize" -f -
```

### ECR images remain

ECR repos have `force_delete = true` in Terraform, so they'll be deleted even with images. If you want to clean images manually first:

```bash
aws ecr batch-delete-image --repository-name wing-check --image-ids "$(aws ecr list-images --repository-name wing-check --query 'imageIds[*]' --output json)"
```

## Cost After Teardown

After running teardown, your monthly cost drops to **$0**. No EKS cluster, no EC2 nodes, no Load Balancer.

To rebuild later, just run through Phases 1-4 again:

```bash
cd terraform && terraform apply
# ... (configure kubectl, deploy apps, deploy monitoring)
```
