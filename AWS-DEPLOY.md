# KhetiSense — AWS Single-Container Docker Deployment Guide

The `aws-deploy` branch packages KhetiSense for zero-friction AWS deployment with `.env` configuration and `data/` seed files (`price-history.jsonl`, `subscriptions.json`) included in the Docker image.

---

## Option 1: One-Command Complete Docker Run (EC2 / Lightsail / Any Docker Host)

Clone `aws-deploy` and run everything in a single container:

```bash
git clone -b aws-deploy <YOUR_REPO_URL> khetisense
cd khetisense

# Build and start on port 3000 (or use -p 80:3000 for HTTP port 80)
docker build -t khetisense:latest .
docker run -d \
  --name khetisense \
  --restart unless-stopped \
  -p 3000:3000 \
  khetisense:latest
```

To persist new `data/` writes across container recreations while still seeding initial data automatically:

```bash
docker run -d \
  --name khetisense \
  --restart unless-stopped \
  -p 3000:3000 \
  -v khetisense_data:/app/data \
  khetisense:latest
```

---

## Option 2: Docker Compose (Recommended on AWS EC2)

```bash
docker compose up -d --build
```

To expose directly on HTTP port 80:

```bash
HOST_PORT=80 docker compose up -d --build
```

Check container status and logs:

```bash
docker compose ps
docker compose logs -f
```

---

## Option 3: Push Image to Amazon ECR (for ECS Fargate / AWS App Runner)

> **Note for Apple Silicon Macs (M1/M2/M3/M4):** Build with `--platform linux/amd64` if deploying to x86_64 ECS/App Runner instances.

```bash
AWS_REGION=ap-south-1
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
ECR_REPO=khetisense

# 1. Authenticate Docker to ECR
aws ecr get-login-password --region $AWS_REGION | \
  docker login --username AWS --password-stdin $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com

# 2. Build (x86_64) & push
docker build --platform linux/amd64 -t $ECR_REPO:latest .
docker tag $ECR_REPO:latest $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$ECR_REPO:latest
docker push $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/$ECR_REPO:latest
```

### AWS ECS / App Runner Settings
- **Container Port:** `3000`
- **Health Check Path:** `/health` (returns HTTP `200` JSON with `status`, `ai`, `db`, `channels`)
- **Environment Overrides:** Any variable passed via ECS Task Definition / App Runner Environment Variables / `-e KEY=VAL` automatically overrides the bundled `.env`.
- **HTTPS Cookie Handling:** Behind an AWS Application Load Balancer (ALB) or App Runner HTTPS endpoint, `X-Forwarded-Proto: https` is honored automatically (`trust proxy` is enabled) so auth cookies set `Secure=true`; over direct EC2 HTTP (`http://<ec2-ip>:3000`), auth cookies work without redirect loops.

---

## Verification

```bash
curl -s http://localhost:3000/health
curl -s http://localhost:3000/api/config
```

