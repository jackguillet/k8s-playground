#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

echo "=== Deploying Wing-Check to EKS ==="

# 1. Create namespaces
echo "Creating namespaces..."
kubectl apply -f "$ROOT_DIR/k8s/namespaces/"

# 2. Install NGINX Ingress Controller
echo "Installing NGINX Ingress Controller..."
helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx 2>/dev/null || true
helm repo update

if helm status ingress-nginx -n ingress-nginx &>/dev/null; then
  echo "ingress-nginx already installed, upgrading..."
  helm upgrade ingress-nginx ingress-nginx/ingress-nginx \
    -n ingress-nginx \
    -f "$ROOT_DIR/k8s/ingress-nginx/values.yaml"
else
  helm install ingress-nginx ingress-nginx/ingress-nginx \
    -n ingress-nginx --create-namespace \
    -f "$ROOT_DIR/k8s/ingress-nginx/values.yaml"
fi

# 3. Check if secrets exist
if ! kubectl get secret wing-check-secrets -n wing-check-apps &>/dev/null; then
  echo ""
  echo "WARNING: wing-check-secrets not found in wing-check-apps namespace."
  echo "Create them before the app can start:"
  echo ""
  echo "  kubectl create secret generic wing-check-secrets \\"
  echo "    --namespace wing-check-apps \\"
  echo "    --from-literal=TURSO_DATABASE_URL='...' \\"
  echo "    --from-literal=TURSO_AUTH_TOKEN='...' \\"
  echo "    --from-literal=BETTER_AUTH_SECRET='...' \\"
  echo "    --from-literal=MAPBOX_ACCESS_TOKEN='...' \\"
  echo "    --from-literal=RESEND_API_KEY='...' \\"
  echo "    --from-literal=CRON_SECRET='...' \\"
  echo "    --from-literal=ANTHROPIC_API_KEY='...'"
  echo ""
fi

# 4. Deploy wing-check
echo "Deploying wing-check..."
kubectl apply -f "$ROOT_DIR/k8s/wing-check/configmap.yaml"
kubectl apply -f "$ROOT_DIR/k8s/wing-check/deployment.yaml"
kubectl apply -f "$ROOT_DIR/k8s/wing-check/service.yaml"
kubectl apply -f "$ROOT_DIR/k8s/wing-check/ingress.yaml"
kubectl apply -f "$ROOT_DIR/k8s/wing-check/cronjob.yaml"
kubectl apply -f "$ROOT_DIR/k8s/wing-check/hpa.yaml"

# 5. Wait for rollout
echo "Waiting for deployment rollout..."
kubectl rollout status deployment/wing-check -n wing-check-apps --timeout=120s

# 6. Get external URL
echo ""
echo "=== Deployment Complete ==="
echo ""
echo "Pods:"
kubectl get pods -n wing-check-apps
echo ""
echo "Ingress:"
kubectl get ingress -n wing-check-apps
echo ""
echo "Load Balancer (may take 2-3 min to provision):"
kubectl get svc -n ingress-nginx ingress-nginx-controller -o jsonpath='{.status.loadBalancer.ingress[0].hostname}'
echo ""
echo ""
echo "Port-forward for local access:"
echo "  kubectl port-forward svc/wing-check 3000:3000 -n wing-check-apps"
