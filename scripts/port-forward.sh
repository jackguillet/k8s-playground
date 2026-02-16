#!/usr/bin/env bash
set -euo pipefail

echo "=== Port Forwarding ==="
echo ""
echo "Starting port-forwards (Ctrl+C to stop all):"
echo "  Wing-Check:  http://localhost:3000"
echo "  Grafana:     http://localhost:3001  (admin/admin)"
echo "  Prometheus:  http://localhost:9090"
echo ""

# Run all port-forwards in background, kill all on exit
trap 'kill $(jobs -p) 2>/dev/null' EXIT

kubectl port-forward svc/wing-check 3000:3000 -n wing-check-apps &
kubectl port-forward svc/kube-prometheus-stack-grafana 3001:80 -n monitoring &
kubectl port-forward svc/kube-prometheus-stack-prometheus 9090:9090 -n monitoring &

wait
