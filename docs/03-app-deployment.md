# App Deployment

## Prerequisites

- EKS cluster is running (`kubectl get nodes` shows Ready)
- ECR repositories exist (`terraform output`)
- Docker is running

## 1. Add standalone output to wing-check

In the **wing-check** repo, update `next.config.ts`:

```ts
const nextConfig: NextConfig = {
  output: 'standalone',
};
```

This produces a self-contained build (~150MB) instead of requiring the full `node_modules` (~1GB).

## 2. Build and push the Docker image

```bash
# From the k8s-playground repo root

# Get ECR URL from terraform
ECR_URL=$(cd terraform && terraform output -raw ecr_wing_check_url)
REGION=$(cd terraform && terraform output -raw region)

# Login to ECR
aws ecr get-login-password --region $REGION | docker login --username AWS --password-stdin $ECR_URL

# Build (context is the wing-check repo)
docker build -t wing-check -f docker/wing-check/Dockerfile ../wing-check

# Tag and push
docker tag wing-check:latest $ECR_URL:latest
docker push $ECR_URL:latest
```

Or use the Makefile: `make build-wing-check && make push-wing-check`

## 3. Update the deployment image

Edit `k8s/wing-check/deployment.yaml` and replace the `image` field with your ECR URL:

```yaml
image: <your-account-id>.dkr.ecr.us-east-1.amazonaws.com/wing-check:latest
```

## 4. Create namespaces and secrets

```bash
# Create namespaces
kubectl apply -f k8s/namespaces/

# Create secrets (fill in your real values)
kubectl create secret generic wing-check-secrets \
  --namespace wing-check-apps \
  --from-literal=TURSO_DATABASE_URL='libsql://...' \
  --from-literal=TURSO_AUTH_TOKEN='...' \
  --from-literal=BETTER_AUTH_SECRET='...' \
  --from-literal=MAPBOX_ACCESS_TOKEN='...' \
  --from-literal=RESEND_API_KEY='...' \
  --from-literal=CRON_SECRET='...' \
  --from-literal=ANTHROPIC_API_KEY='...'
```

## 5. Deploy

```bash
kubectl apply -f k8s/wing-check/configmap.yaml
kubectl apply -f k8s/wing-check/deployment.yaml
kubectl apply -f k8s/wing-check/service.yaml
kubectl apply -f k8s/wing-check/cronjob.yaml
kubectl apply -f k8s/wing-check/hpa.yaml
```

## 6. Verify

```bash
# Check pods are running
kubectl get pods -n wing-check-apps

# Check logs
kubectl logs -n wing-check-apps -l app=wing-check

# Port-forward to test locally
kubectl port-forward svc/wing-check 3000:3000 -n wing-check-apps
# Visit http://localhost:3000
```

## 7. CronJob

The daily alert check runs at 06:00 UTC. Check its status:

```bash
kubectl get cronjobs -n wing-check-apps
kubectl get jobs -n wing-check-apps
```
