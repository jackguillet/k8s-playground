# Custom Dashboards

## Wing-Check Metrics Endpoint

Wing-check exposes a Prometheus-compatible `/api/metrics` endpoint with these custom metrics:

| Metric | Type | Description |
|--------|------|-------------|
| `wingcheck_forecast_fetches_total` | Counter | Forecast API calls |
| `wingcheck_alerts_sent_total` | Counter | Alert emails sent |
| `wingcheck_overview_generations_total` | Counter | AI overview generations |
| `wingcheck_http_requests_total` | Counter | HTTP requests by route/method/status |
| `wingcheck_http_request_duration_seconds` | Histogram | Request latency |

Plus default Node.js metrics (GC, event loop, heap, etc.).

## ServiceMonitor

The `ServiceMonitor` in `k8s/wing-check/service-monitor.yaml` tells Prometheus to scrape `/api/metrics` on the wing-check service every 30 seconds.

Apply it:

```bash
kubectl apply -f k8s/wing-check/service-monitor.yaml
```

Verify in Prometheus targets: http://localhost:9090/targets — look for `wing-check-apps/wing-check`.

## Grafana Dashboard

The "Wing Check" dashboard is auto-loaded via a ConfigMap with the `grafana_dashboard: "1"` label. Grafana's sidecar picks it up automatically.

### Panels

1. **Request Rate** — `sum(rate(wingcheck_http_requests_total[5m])) by (route)`
2. **Request Latency (p95)** — histogram quantile
3. **Forecast Fetches (24h)** — stat panel
4. **Alerts Sent (24h)** — stat panel
5. **Overview Generations (24h)** — stat panel
6. **Pod CPU Usage** — per-pod CPU from cAdvisor
7. **Pod Memory Usage** — per-pod working set bytes
8. **CronJob History** — succeeded/failed job table

### Customizing

Edit `k8s/monitoring/dashboards/wing-check.json`, then update the ConfigMap:

```bash
# Regenerate the ConfigMap from the JSON file
kubectl create configmap wing-check-dashboard \
  --from-file=wing-check.json=k8s/monitoring/dashboards/wing-check.json \
  --namespace monitoring \
  --dry-run=client -o yaml | kubectl apply -f -

# Add the sidecar label
kubectl label configmap wing-check-dashboard grafana_dashboard=1 -n monitoring --overwrite
```

Or edit directly in Grafana's UI and export when satisfied.

## Adding Wing-Check Metrics (in wing-check repo)

To instrument wing-check with Prometheus metrics:

1. Install `prom-client`:
   ```bash
   npm install prom-client
   ```

2. Create `src/app/api/metrics/route.ts`:
   ```ts
   import client from 'prom-client';

   client.collectDefaultMetrics();

   export const forecastFetches = new client.Counter({
     name: 'wingcheck_forecast_fetches_total',
     help: 'Total forecast API fetches',
   });

   export const alertsSent = new client.Counter({
     name: 'wingcheck_alerts_sent_total',
     help: 'Total alert emails sent',
   });

   export const overviewGenerations = new client.Counter({
     name: 'wingcheck_overview_generations_total',
     help: 'Total AI overview generations',
   });

   export async function GET() {
     return new Response(await client.register.metrics(), {
       headers: { 'Content-Type': client.register.contentType },
     });
   }
   ```

3. Import and increment counters in relevant code paths.
