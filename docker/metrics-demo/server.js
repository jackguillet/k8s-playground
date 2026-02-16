const express = require("express");
const client = require("prom-client");

const app = express();
const PORT = process.env.PORT || 8080;

// Collect default Node.js metrics (GC, event loop, memory, etc.)
client.collectDefaultMetrics();

// --- Custom metrics ---

// Counter: total HTTP requests by method and status
const httpRequestsTotal = new client.Counter({
  name: "demo_http_requests_total",
  help: "Total number of HTTP requests",
  labelNames: ["method", "route", "status"],
});

// Histogram: request duration in seconds
const httpRequestDuration = new client.Histogram({
  name: "demo_http_request_duration_seconds",
  help: "HTTP request duration in seconds",
  labelNames: ["method", "route"],
  buckets: [0.01, 0.05, 0.1, 0.5, 1, 2, 5],
});

// Gauge: simulated active connections
const activeConnections = new client.Gauge({
  name: "demo_active_connections",
  help: "Number of active connections (simulated)",
});

// Simulate fluctuating active connections
setInterval(() => {
  activeConnections.set(Math.floor(Math.random() * 50) + 10);
}, 5000);

// --- Middleware ---

app.use((req, res, next) => {
  const end = httpRequestDuration.startTimer({
    method: req.method,
    route: req.path,
  });

  res.on("finish", () => {
    end();
    httpRequestsTotal.inc({
      method: req.method,
      route: req.path,
      status: res.statusCode,
    });
  });

  next();
});

// --- Routes ---

app.get("/", (_req, res) => {
  res.json({
    service: "metrics-demo",
    endpoints: ["/", "/health", "/metrics", "/slow", "/error"],
  });
});

app.get("/health", (_req, res) => {
  res.json({ status: "ok" });
});

// Simulate a slow endpoint (random 100-2000ms delay)
app.get("/slow", (_req, res) => {
  const delay = Math.floor(Math.random() * 1900) + 100;
  setTimeout(() => {
    res.json({ delay_ms: delay });
  }, delay);
});

// Simulate errors (50% chance of 500)
app.get("/error", (_req, res) => {
  if (Math.random() > 0.5) {
    res.status(500).json({ error: "simulated error" });
  } else {
    res.json({ status: "ok (lucky)" });
  }
});

// Prometheus metrics endpoint
app.get("/metrics", async (_req, res) => {
  res.set("Content-Type", client.register.contentType);
  res.end(await client.register.metrics());
});

app.listen(PORT, () => {
  console.log(`metrics-demo listening on port ${PORT}`);
});
