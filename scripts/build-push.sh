#!/usr/bin/env bash
set -Eeuo pipefail
cd "$(dirname "$0")/.."
: "${AWS_REGION:?Set AWS_REGION}" "${CLUSTER:?Set CLUSTER}" "${IMAGE_TAG:?Set IMAGE_TAG}"
export AWS_DEFAULT_REGION="$AWS_REGION" AWS_PAGER=""
mkdir -p reports
ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
REGISTRY="$ACCOUNT.dkr.ecr.$AWS_REGION.amazonaws.com"
trap 'docker logout "$REGISTRY" >/dev/null 2>&1 || true' EXIT
aws ecr get-login-password --region "$AWS_REGION" | docker login --username AWS --password-stdin "$REGISTRY"
for svc in time profile frontend; do
  image="$REGISTRY/$CLUSTER/$svc:$IMAGE_TAG"
  docker build --pull -t "$image" "services/$svc"
  # Scan every image; block fixable HIGH/CRITICAL findings. No secrets in images.
  docker run --rm -v /var/run/docker.sock:/var/run/docker.sock -v "$PWD/reports:/reports" -v worldtime-trivy-cache:/root/.cache/ aquasec/trivy:0.76.2 image --scanners vuln --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1 --format json --output "/reports/$svc-trivy.json" "$image"
  docker push "$image"
done