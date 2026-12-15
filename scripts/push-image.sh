#!/usr/bin/env bash
# Publica la imagen de FastAPI en el repositorio creado por el módulo ECR.
# Uso: scripts/push-image.sh [imagen-local] [tag]
set -euo pipefail

LOCAL_IMAGE="${1:-juanarturo/users-api:prod}"
TAG="${2:-prod}"
cd "$(dirname "$0")/.."

REPO_URL="$(terraform output -raw ecr_repository_url)"
REGISTRY="${REPO_URL%%/*}"
REGION="$(echo "$REGISTRY" | cut -d. -f4)"

aws ecr get-login-password --region "$REGION" | docker login --username AWS --password-stdin "$REGISTRY"
docker tag "$LOCAL_IMAGE" "$REPO_URL:$TAG"
docker push "$REPO_URL:$TAG"
