.PHONY: init plan apply destroy deploy-app deploy-monitoring port-forward teardown

# Terraform
init:
	cd terraform && terraform init

plan:
	cd terraform && terraform plan

apply:
	cd terraform && terraform apply

destroy:
	cd terraform && terraform destroy

# Kubernetes
deploy-app:
	./scripts/deploy-app.sh

deploy-monitoring:
	./scripts/deploy-monitoring.sh

port-forward:
	./scripts/port-forward.sh

teardown:
	./scripts/teardown.sh

# Docker — build and push images to ECR
ECR_URL := $(shell cd terraform && terraform output -raw ecr_wing_check_url 2>/dev/null)
ECR_METRICS_URL := $(shell cd terraform && terraform output -raw ecr_metrics_demo_url 2>/dev/null)
REGION := $(shell cd terraform && terraform output -raw region 2>/dev/null)

docker-login:
	aws ecr get-login-password --region $(REGION) | docker login --username AWS --password-stdin $(ECR_URL)

build-wing-check:
	docker build -t wing-check -f docker/wing-check/Dockerfile ../wing-check

push-wing-check: docker-login
	docker tag wing-check:latest $(ECR_URL):latest
	docker push $(ECR_URL):latest

build-metrics-demo:
	docker build -t metrics-demo -f docker/metrics-demo/Dockerfile docker/metrics-demo

push-metrics-demo: docker-login
	docker tag metrics-demo:latest $(ECR_METRICS_URL):latest
	docker push $(ECR_METRICS_URL):latest

build-all: build-wing-check build-metrics-demo
push-all: push-wing-check push-metrics-demo
