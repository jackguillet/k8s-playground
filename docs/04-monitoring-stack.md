# Monitoring Stack

## What Gets Deployed

The **kube-prometheus-stack** Helm chart installs:

| Component | Purpose |
|-----------|---------|
| **Prometheus** | Time-series metrics database + scraping |
| **Grafana** | Dashboards and visualization |
| **AlertManager** | Alert routing and notifications |
| **node-exporter** | Host-level metrics (CPU, memory, disk, network) |
| **kube-state-metrics** | Kubernetes object metrics (pods, deployments, etc.) |
| **Prometheus Operator** | Manages Prometheus instances via CRDs (ServiceMonitor, etc.) |

Additionally, **metrics-demo** is a custom Express.js app that exposes:
- `demo_http_requests_total` (Counter) — total requests by method/route/status
- `demo_http_request_duration_seconds` (Histogram) — request latency distribution
- `demo_active_connections` (Gauge) — simulated connection count
- Default Node.js metrics (GC, event loop, heap, etc.)

## Deploy

```bash
./scripts/deploy-monitoring.sh
```

## Access

```bash
# All services at once
./scripts/port-forward.sh

# Or individually:
kubectl port-forward svc/kube-prometheus-stack-grafana 3001:80 -n monitoring
kubectl port-forward svc/kube-prometheus-stack-prometheus 9090:9090 -n monitoring
```

- **Grafana**: http://localhost:3001 (admin / admin)
- **Prometheus**: http://localhost:9090

## Verify

### Grafana
1. Log in at http://localhost:3001
2. Go to Dashboards — you should see pre-loaded K8s dashboards
3. Try "Kubernetes / Compute Resources / Namespace (Pods)"

### Prometheus
1. Open http://localhost:9090/targets
2. All targets should show as **UP**
3. Try a PromQL query: `rate(demo_http_requests_total[5m])`

### Metrics-Demo
Generate some traffic to see metrics:

```bash
# Port-forward metrics-demo
kubectl port-forward svc/metrics-demo 8080:8080 -n wing-check-apps

# Hit endpoints to generate data
for i in $(seq 1 20); do curl -s localhost:8080/slow > /dev/null; done
for i in $(seq 1 20); do curl -s localhost:8080/error > /dev/null; done
```

## Resource Budget

All monitoring components are resource-constrained for a single t3.medium node:

| Component | CPU Request | Memory Request |
|-----------|-------------|----------------|
| Prometheus | 200m | 512Mi |
| Grafana | 100m | 128Mi |
| AlertManager | 50m | 64Mi |
| node-exporter | 50m | 30Mi |
| kube-state-metrics | 50m | 64Mi |
| Prometheus Operator | 100m | 100Mi |
| **Total monitoring** | **550m** | **~900Mi** |

With wing-check (2 replicas at 100m/128Mi each) and metrics-demo (50m/64Mi), total requests are ~1000m CPU and ~1.3Gi memory — fits within t3.medium's 2 vCPU / 4 GiB.
