terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  backend "s3" {
    bucket = "devops-demo-terraform-state"
    key    = "project1-news-website/terraform.tfstate"
    region = "ap-south-1"
  }
}

provider "aws" {
  region = var.aws_region
}

# ─── VPC ───────────────────────────────────
resource "aws_vpc" "news_vpc" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  tags = { Name = "news-vpc-${var.environment}", Environment = var.environment }
}

resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.news_vpc.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = true
  tags = { Name = "news-public-subnet-${var.environment}" }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.news_vpc.id
  tags   = { Name = "news-igw-${var.environment}" }
}

resource "aws_route_table" "public" {
  vpc_id = aws_vpc.news_vpc.id
  route { cidr_block = "0.0.0.0/0"; gateway_id = aws_internet_gateway.igw.id }
  tags = { Name = "news-rt-${var.environment}" }
}

resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# ─── SECURITY GROUP ────────────────────────
resource "aws_security_group" "news_sg" {
  name        = "news-sg-${var.environment}"
  description = "News Website Security Group"
  vpc_id      = aws_vpc.news_vpc.id

  ingress { from_port = 22;  to_port = 22;  protocol = "tcp"; cidr_blocks = ["0.0.0.0/0"]; description = "SSH" }
  ingress { from_port = 80;  to_port = 80;  protocol = "tcp"; cidr_blocks = ["0.0.0.0/0"]; description = "HTTP" }
  ingress { from_port = 443; to_port = 443; protocol = "tcp"; cidr_blocks = ["0.0.0.0/0"]; description = "HTTPS" }
  egress  { from_port = 0;   to_port = 0;   protocol = "-1";  cidr_blocks = ["0.0.0.0/0"] }

  tags = { Name = "news-sg-${var.environment}", Environment = var.environment }
}

# ─── IAM ROLE FOR EC2 ──────────────────────
resource "aws_iam_role" "ec2_role" {
  name = "news-ec2-role-${var.environment}"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{ Action = "sts:AssumeRole"; Effect = "Allow"; Principal = { Service = "ec2.amazonaws.com" } }]
  })
}

resource "aws_iam_role_policy_attachment" "ecr_access" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
}

resource "aws_iam_instance_profile" "ec2_profile" {
  name = "news-ec2-profile-${var.environment}"
  role = aws_iam_role.ec2_role.name
}

# ─── EC2 INSTANCE ──────────────────────────
resource "aws_instance" "news_server" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.news_sg.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2_profile.name
  key_name               = var.key_pair_name

  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y docker git
    systemctl start docker
    systemctl enable docker
    usermod -aG docker ec2-user
    curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    chmod +x /usr/local/bin/docker-compose
    mkdir -p /home/ec2-user/news-website
    echo "✅ EC2 setup complete for ${var.environment}"
  EOF

  tags = {
    Name        = "news-server-${var.environment}"
    Environment = var.environment
    Project     = "project1-news-website"
  }
}

# ─── ECR REPOS ─────────────────────────────
resource "aws_ecr_repository" "backend" {
  name                 = "news-backend"
  image_tag_mutability = "MUTABLE"
  image_scanning_configuration { scan_on_push = true }
  tags = { Environment = var.environment }
}

resource "aws_ecr_repository" "frontend" {
  name                 = "news-frontend"
  image_tag_mutability = "MUTABLE"
  image_scanning_configuration { scan_on_push = true }
  tags = { Environment = var.environment }
}

# ─── DATA SOURCES ──────────────────────────
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]
  filter { name = "name"; values = ["amzn2-ami-hvm-*-x86_64-gp2"] }
}

# ─── OUTPUTS ───────────────────────────────
output "ec2_public_ip"      { value = aws_instance.news_server.public_ip }
output "ec2_public_dns"     { value = aws_instance.news_server.public_dns }
output "ecr_backend_url"    { value = aws_ecr_repository.backend.repository_url }
output "ecr_frontend_url"   { value = aws_ecr_repository.frontend.repository_url }
