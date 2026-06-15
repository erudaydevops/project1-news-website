# Project 1 — News Articles Website
# DevOps Demo Project | Stack: Node.js + React + Docker + AWS EC2 + GitHub Actions + Terraform

## 🏗️ Architecture

```
GitHub Push → GitHub Actions (Test → Build → Push ECR → Deploy EC2)
                                 ↓
                         AWS EC2 (Docker Compose)
                         ┌──────────────────────┐
                         │  nginx (port 80)      │
                         │  ├── frontend (React) │
                         │  └── backend (Node)   │
                         └──────────────────────┘
```

## 📁 Structure

```
project1-news-website/
├── backend/            # Node.js + Express REST API
│   ├── src/index.js   # Main API file
│   ├── src/index.test.js
│   ├── Dockerfile     # Multi-stage build
│   └── package.json
├── frontend/           # HTML/CSS/JS News UI
│   ├── src/index.html
│   └── Dockerfile
├── nginx/nginx.conf    # Reverse proxy
├── terraform/          # AWS Infrastructure as Code
│   ├── main.tf        # EC2, ECR, VPC, IAM
│   ├── variables.tf
│   ├── test.tfvars    # Test env config
│   └── prod.tfvars    # Prod env config
├── .github/workflows/deploy.yml  # CI/CD Pipeline
├── docker-compose.yml      # Dev environment
├── docker-compose.prod.yml # Production environment
└── README.md
```

## 🚀 Quick Start (Local Dev)

```bash
# Start all services
docker-compose up --build

# Open browser
http://localhost      # Frontend (News UI)
http://localhost:5000/health  # Backend health
http://localhost:5000/api/articles  # API
```

## ☁️ AWS Infrastructure Setup

### 1. Create Terraform state bucket
```bash
aws s3 mb s3://devops-demo-terraform-state --region ap-south-1
```

### 2. Deploy TEST environment
```bash
cd terraform
terraform init
terraform apply -var-file=test.tfvars
```

### 3. Deploy PROD environment
```bash
terraform apply -var-file=prod.tfvars
```

## 🔐 GitHub Secrets Required

Set these in: `Settings → Secrets and Variables → Actions`

| Secret | Description |
|--------|-------------|
| `AWS_ACCESS_KEY_ID` | AWS IAM User key |
| `AWS_SECRET_ACCESS_KEY` | AWS IAM User secret |
| `AWS_ACCOUNT_ID` | Your AWS account ID (082972943693) |
| `EC2_TEST_HOST` | Test EC2 public IP |
| `EC2_PROD_HOST` | Prod EC2 public IP |
| `EC2_SSH_PRIVATE_KEY` | SSH private key content |

## 🔄 CI/CD Flow

| Branch | Action |
|--------|--------|
| Any PR | Run Tests only |
| `develop` push | Test → Build → Deploy to TEST |
| `main` push | Test → Build → Deploy to PROD |

## 🌍 Environments

| Environment | Branch | Instance Type |
|-------------|--------|--------------|
| Dev | Local | Docker Compose |
| Test | `develop` | t2.micro |
| Prod | `main` | t2.small |

## 📋 API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/health` | Health check |
| GET | `/api/articles` | All articles |
| GET | `/api/articles/:id` | Single article |
| GET | `/api/categories` | Categories list |
