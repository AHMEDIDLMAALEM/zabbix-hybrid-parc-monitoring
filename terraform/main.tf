terraform {
  required_version = ">= 1.0"
  
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
  
  # Pour AWS Learner Lab, les credentials sont gérés via:
  # - Variables d'environnement (AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY, AWS_SESSION_TOKEN)
  # - ou fichier ~/.aws/credentials
}

# Variables
variable "aws_region" {
  description = "AWS Region pour le déploiement"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Nom du projet"
  type        = string
  default     = "zabbix-monitoring"
}

variable "student_name" {
  description = "Nom de l'étudiant (pour les tags)"
  type        = string
  default     = "Ahmed-idlmaalem"
}

# VPC
resource "aws_vpc" "main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = {
    Name    = "${var.student_name}-${var.project_name}-vpc"
    Project = var.project_name
    Student = var.student_name
  }
}

# Internet Gateway
resource "aws_internet_gateway" "main" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name    = "${var.student_name}-${var.project_name}-igw"
    Project = var.project_name
  }
}

# Subnet Public
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "${var.aws_region}a"
  map_public_ip_on_launch = true

  tags = {
    Name    = "${var.student_name}-${var.project_name}-public-subnet"
    Project = var.project_name
  }
}

# Route Table
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.main.id
  }

  tags = {
    Name    = "${var.student_name}-${var.project_name}-public-rt"
    Project = var.project_name
  }
}

# Route Table Association
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# Security Group - Zabbix Server
resource "aws_security_group" "zabbix_server" {
  name        = "${var.student_name}-zabbix-server-sg"
  description = "Security group for Zabbix Server"
  vpc_id      = aws_vpc.main.id

  # SSH
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "SSH access"
  }

  # HTTP
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTP for Zabbix Web"
  }

  # HTTPS
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTPS for Zabbix Web"
  }

  # Zabbix Server Port
  ingress {
    from_port   = 10051
    to_port     = 10051
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
    description = "Zabbix Server port"
  }

  # Egress (sortant)
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow all outbound traffic"
  }

  tags = {
    Name    = "${var.student_name}-zabbix-server-sg"
    Project = var.project_name
  }
}

# Security Group - Linux Client
resource "aws_security_group" "linux_client" {
  name        = "${var.student_name}-linux-client-sg"
  description = "Security group for Linux monitored client"
  vpc_id      = aws_vpc.main.id

  # SSH
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "SSH access"
  }

  # Zabbix Agent
  ingress {
    from_port       = 10050
    to_port         = 10050
    protocol        = "tcp"
    security_groups = [aws_security_group.zabbix_server.id]
    description     = "Zabbix Agent port"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "${var.student_name}-linux-client-sg"
    Project = var.project_name
  }
}

# Security Group - Windows Client
resource "aws_security_group" "windows_client" {
  name        = "${var.student_name}-windows-client-sg"
  description = "Security group for Windows monitored client"
  vpc_id      = aws_vpc.main.id

  # RDP
  ingress {
    from_port   = 3389
    to_port     = 3389
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "RDP access"
  }

  # Zabbix Agent
  ingress {
    from_port       = 10050
    to_port         = 10050
    protocol        = "tcp"
    security_groups = [aws_security_group.zabbix_server.id]
    description     = "Zabbix Agent port"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "${var.student_name}-windows-client-sg"
    Project = var.project_name
  }
}

# Outputs
output "vpc_id" {
  description = "ID du VPC"
  value       = aws_vpc.main.id
}

output "public_subnet_id" {
  description = "ID du subnet public"
  value       = aws_subnet.public.id
}

output "zabbix_sg_id" {
  description = "ID du Security Group Zabbix"
  value       = aws_security_group.zabbix_server.id
}

output "linux_client_sg_id" {
  description = "ID du Security Group Linux Client"
  value       = aws_security_group.linux_client.id
}

output "windows_client_sg_id" {
  description = "ID du Security Group Windows Client"
  value       = aws_security_group.windows_client.id
}
