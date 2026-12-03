#!/bin/bash
set -euo pipefail

AWS_REGION="ap-southeast-2"
ECR_REGISTRY="867133439550.dkr.ecr.ap-southeast-2.amazonaws.com"
IMAGE_TAG="${1:?Usage: deploy.sh <image-tag>}"

export ECR_REGISTRY
export IMAGE_TAG

cd /home/ubuntu/aws-ecommerce-project/aws-ecommerce-devops/compose

echo "Logging in to Amazon ECR..."

aws ecr get-login-password --region "$AWS_REGION" \
  | docker login --username AWS --password-stdin "$ECR_REGISTRY"

echo "Pulling application images..."

docker compose pull backend frontend

echo "Deploying application..."

docker compose up -d --no-build

echo "Checking application health..."

for attempt in $(seq 1 12); do
    if curl -fsS http://localhost:8080/api; then
        echo ""
        echo "Deployment successful!"
        exit 0
    fi

    echo "Application not ready yet. Attempt $attempt/12"
    sleep 5
done

echo "Deployment failed: application did not become healthy."

docker compose ps
docker compose logs --tail=50 backend frontend

exit 1
