#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

echo "=== K8s Playground Teardown ==="
echo ""
echo "This will destroy ALL resources (EKS cluster, ECR repos, VPC)."
echo "Order: Helm charts → K8s namespaces → Terraform destroy"
echo ""
read -p "Are you sure? (yes/no): " CONFIRM

if [ "$CONFIRM" != "yes" ]; then
  echo "Aborted."
  exit 0
fi

# 1. Uninstall monitoring stack (releases PVCs)
echo ""
echo "[1/5] Uninstalling kube-prometheus-stack..."
if helm status kube-prometheus-stack -n monitoring &>/dev/null; then
  helm uninstall kube-prometheus-stack -n monitoring
  echo "Waiting for pods to terminate..."
  sleep 10
else
  echo "kube-prometheus-stack not found, skipping."
fi

# 2. Uninstall ingress controller (releases the NLB — important to avoid orphaned LB)
echo ""
echo "[2/5] Uninstalling ingress-nginx..."
if helm status ingress-nginx -n ingress-nginx &>/dev/null; then
  helm uninstall ingress-nginx -n ingress-nginx
  echo "Waiting for Load Balancer to be released (this may take 1-2 minutes)..."
  sleep 30
else
  echo "ingress-nginx not found, skipping."
fi

# 3. Delete namespaces (cleans up remaining resources)
echo ""
echo "[3/5] Deleting Kubernetes namespaces..."
kubectl delete namespace wing-check-apps --ignore-not-found --timeout=60s
kubectl delete namespace monitoring --ignore-not-found --timeout=60s
kubectl delete namespace ingress-nginx --ignore-not-found --timeout=60s

# 4. Wait for LB to fully release before destroying VPC
echo ""
echo "[4/5] Waiting for AWS resources to settle..."
sleep 15

# 5. Terraform destroy
echo ""
echo "[5/5] Destroying Terraform infrastructure..."
cd "$ROOT_DIR/terraform"
terraform destroy -auto-approve

echo ""
echo "=== Teardown Complete ==="
echo "All AWS resources have been destroyed."
