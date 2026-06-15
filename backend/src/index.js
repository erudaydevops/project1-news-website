const express = require('express');
const cors = require('cors');
const app = express();

app.use(cors());
app.use(express.json());

const articles = [
  { id: 1, title: "AWS re:Invent 2025 Highlights", category: "Cloud", author: "DevOps Team", date: "2025-12-05", content: "AWS announced several new services including enhanced EKS features and improved CodePipeline integrations.", image: "https://picsum.photos/seed/aws/800/400" },
  { id: 2, title: "Kubernetes 1.32 Released", category: "DevOps", author: "K8s Community", date: "2025-12-01", content: "The latest Kubernetes release brings improved autoscaling, better HPA support, and security enhancements.", image: "https://picsum.photos/seed/k8s/800/400" },
  { id: 3, title: "Docker Best Practices 2025", category: "Containers", author: "Uday Patil", date: "2025-11-28", content: "Multi-stage builds, layer caching, and security scanning are must-know Docker best practices for production.", image: "https://picsum.photos/seed/docker/800/400" },
  { id: 4, title: "Terraform 2.0 Features", category: "IaC", author: "HashiCorp", date: "2025-11-20", content: "Terraform introduces improved state management, better module versioning, and native cloud integrations.", image: "https://picsum.photos/seed/terraform/800/400" },
  { id: 5, title: "GitHub Actions Advanced Workflows", category: "CI/CD", author: "Uday Patil", date: "2025-11-15", content: "Reusable workflows, matrix strategies, and self-hosted runners make GitHub Actions extremely powerful.", image: "https://picsum.photos/seed/github/800/400" },
  { id: 6, title: "ArgoCD GitOps in Production", category: "DevOps", author: "CNCF", date: "2025-11-10", content: "GitOps with ArgoCD enables declarative, version-controlled deployments for Kubernetes clusters.", image: "https://picsum.photos/seed/argocd/800/400" },
];

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'healthy', environment: process.env.NODE_ENV || 'development', timestamp: new Date().toISOString() });
});

// Get all articles
app.get('/api/articles', (req, res) => {
  const { category, limit = 10 } = req.query;
  let result = articles;
  if (category) result = articles.filter(a => a.category.toLowerCase() === category.toLowerCase());
  res.json({ success: true, count: result.length, data: result.slice(0, parseInt(limit)) });
});

// Get single article
app.get('/api/articles/:id', (req, res) => {
  const article = articles.find(a => a.id === parseInt(req.params.id));
  if (!article) return res.status(404).json({ success: false, message: 'Article not found' });
  res.json({ success: true, data: article });
});

// Get categories
app.get('/api/categories', (req, res) => {
  const categories = [...new Set(articles.map(a => a.category))];
  res.json({ success: true, data: categories });
});

const PORT = process.env.PORT || 5000;
app.listen(PORT, () => console.log(`🚀 News API running on port ${PORT} | ENV: ${process.env.NODE_ENV || 'development'}`));
