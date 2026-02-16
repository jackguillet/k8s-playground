#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

echo "=== Deploying Monitoring Stack ==="

# 1. Ensure monitoring namespace exists
kubectl apply -f "$ROOT_DIR/k8s/namespaces/monitoring.yaml"

# 2. Add Helm repos
echo "Adding Helm repos..."
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts 2>/dev/null || true
helm repo update

# 3. Install kube-prometheus-stack
echo "Installing kube-prometheus-stack..."
if helm status kube-prometheus-stack -n monitoring &>/dev/null; then
  echo "kube-prometheus-stack already installed, upgrading..."
  helm upgrade kube-prometheus-stack prometheus-community/kube-prometheus-stack \
    -n monitoring \
    -f "$ROOT_DIR/k8s/monitoring/values.yaml"
else
  helm install kube-prometheus-stack prometheus-community/kube-prometheus-stack \
    -n monitoring \
    -f "$ROOT_DIR/k8s/monitoring/values.yaml"
fi

# 4. Deploy metrics-demo app
echo "Deploying metrics-demo..."
kubectl apply -f "$ROOT_DIR/k8s/metrics-demo/"

# 5. Apply custom dashboards (if they exist)
if [ -f "$ROOT_DIR/k8s/monitoring/dashboards/configmap-dashboards.yaml" ]; then
  echo "Applying custom dashboards..."
  kubectl apply -f "$ROOT_DIR/k8s/monitoring/dashboards/configmap-dashboards.yaml"
fi

# 6. Wait for Grafana
echo "Waiting for Grafana to be ready..."
kubectl rollout status deployment/kube-prometheus-stack-grafana -n monitoring --timeout=120s

echo ""
echo "=== Monitoring Stack Deployed ==="
echo ""
echo "Pods:"
kubectl get pods -n monitoring
echo ""
echo "Access Grafana:"
echo "  kubectl port-forward svc/kube-prometheus-stack-grafana 3001:80 -n monitoring"
echo "  URL:      http://localhost:3001"
echo "  Username: admin"
echo "  Password: admin"
echo ""
echo "Access Prometheus:"
echo "  kubectl port-forward svc/kube-prometheus-stack-prometheus 9090:9090 -n monitoring"
echo "  URL: http://localhost:9090"
