#!/usr/bin/env bash
set -euo pipefail

echo "=== K8s Playground — Tool Setup ==="

check_installed() {
  if command -v "$1" &>/dev/null; then
    echo "[OK] $1 is installed: $($1 --version 2>&1 | head -1)"
    return 0
  else
    echo "[MISSING] $1"
    return 1
  fi
}

echo ""
echo "Checking prerequisites..."
echo ""

MISSING=()

check_installed terraform || MISSING+=(terraform)
check_installed kubectl || MISSING+=(kubectl)
check_installed helm || MISSING+=(helm)
check_installed aws || MISSING+=(aws)
check_installed docker || MISSING+=(docker)

echo ""

if [ ${#MISSING[@]} -eq 0 ]; then
  echo "All tools are installed!"
  exit 0
fi

echo "Missing tools: ${MISSING[*]}"
echo ""

# Detect OS
if [[ "$OSTYPE" == "darwin"* ]]; then
  if ! command -v brew &>/dev/null; then
    echo "Homebrew not found. Install it from https://brew.sh"
    exit 1
  fi

  for tool in "${MISSING[@]}"; do
    case "$tool" in
      terraform)
        echo "Installing terraform..."
        brew tap hashicorp/tap
        brew install hashicorp/tap/terraform
        ;;
      kubectl)
        echo "Installing kubectl..."
        brew install kubectl
        ;;
      helm)
        echo "Installing helm..."
        brew install helm
        ;;
      aws)
        echo "Installing AWS CLI..."
        brew install awscli
        ;;
      docker)
        echo "Docker Desktop required. Download from https://www.docker.com/products/docker-desktop/"
        ;;
    esac
  done
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
  echo "Linux detected. Install missing tools manually:"
  for tool in "${MISSING[@]}"; do
    case "$tool" in
      terraform) echo "  terraform: https://developer.hashicorp.com/terraform/install" ;;
      kubectl)   echo "  kubectl:   https://kubernetes.io/docs/tasks/tools/install-kubectl-linux/" ;;
      helm)      echo "  helm:      https://helm.sh/docs/intro/install/" ;;
      aws)       echo "  aws:       https://docs.aws.amazon.com/cli/latest/userguide/getting-started-install.html" ;;
      docker)    echo "  docker:    https://docs.docker.com/engine/install/" ;;
    esac
  done
fi

echo ""
echo "Done. Re-run this script to verify."
