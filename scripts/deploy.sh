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

curl -fsS http://localhost:8080/api

echo "Deployment successful!"
