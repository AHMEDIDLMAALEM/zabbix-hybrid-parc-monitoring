# EC2 Instances

# Data source pour récupérer la dernière AMI Ubuntu
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Data source pour récupérer la dernière AMI Windows Server
data "aws_ami" "windows" {
  most_recent = true
  owners      = ["801119661308"] # Amazon

  filter {
    name   = "name"
    values = ["Windows_Server-2022-English-Full-Base-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

# Key Pair (à créer manuellement ou via AWS CLI)
# Pour créer: aws ec2 create-key-pair --key-name zabbix-key --query 'KeyMaterial' --output text > zabbix-key.pem
variable "key_name" {
  description = "Nom de la clé SSH (à créer dans AWS)"
  type        = string
  default     = "zabbix-key"
}

# Instance Zabbix Server
resource "aws_instance" "zabbix_server" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.large"
  
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.zabbix_server.id]
  associate_public_ip_address = true
  key_name                    = var.key_name

  root_block_device {
    volume_size = 30
    volume_type = "gp3"
  }

  user_data = <<-EOF
              #!/bin/bash
              apt-get update
              apt-get install -y docker.io docker-compose git
              systemctl enable docker
              systemctl start docker
              usermod -aG docker ubuntu
              
              # Créer le répertoire pour Zabbix
              mkdir -p /opt/zabbix
              
              # Message de bienvenue
              echo "Zabbix Server initialized. Please configure Docker Compose." > /home/ubuntu/README.txt
              EOF

  tags = {
    Name    = "${var.student_name}-Zabbix-Server"
    Project = var.project_name
    Role    = "Zabbix-Server"
  }
}

# Instance Linux Client
resource "aws_instance" "linux_client" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.medium"
  
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.linux_client.id]
  associate_public_ip_address = true
  key_name                    = var.key_name

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  user_data = <<-EOF
              #!/bin/bash
              apt-get update
              apt-get install -y wget
              echo "Linux Client ready for Zabbix Agent installation" > /home/ubuntu/README.txt
              EOF

  tags = {
    Name    = "${var.student_name}-Linux-Client"
    Project = var.project_name
    Role    = "Monitored-Client"
  }
}

# Instance Windows Client
resource "aws_instance" "windows_client" {
  ami           = data.aws_ami.windows.id
  instance_type = "t3.large"
  
  subnet_id                   = aws_subnet.public.id
  vpc_security_group_ids      = [aws_security_group.windows_client.id]
  associate_public_ip_address = true
  key_name                    = var.key_name

  root_block_device {
    volume_size = 50
    volume_type = "gp3"
  }

  tags = {
    Name    = "${var.student_name}-Windows-Client"
    Project = var.project_name
    Role    = "Monitored-Client"
  }
}

# Outputs pour les IPs
output "zabbix_server_public_ip" {
  description = "IP publique du serveur Zabbix"
  value       = aws_instance.zabbix_server.public_ip
}

output "zabbix_server_private_ip" {
  description = "IP privée du serveur Zabbix"
  value       = aws_instance.zabbix_server.private_ip
}

output "linux_client_public_ip" {
  description = "IP publique du client Linux"
  value       = aws_instance.linux_client.public_ip
}

output "linux_client_private_ip" {
  description = "IP privée du client Linux"
  value       = aws_instance.linux_client.private_ip
}

output "windows_client_public_ip" {
  description = "IP publique du client Windows"
  value       = aws_instance.windows_client.public_ip
}

output "windows_client_private_ip" {
  description = "IP privée du client Windows"
  value       = aws_instance.windows_client.private_ip
}

output "ssh_command_zabbix" {
  description = "Commande SSH pour se connecter au serveur Zabbix"
  value       = "ssh -i ${var.key_name}.pem ubuntu@${aws_instance.zabbix_server.public_ip}"
}

output "ssh_command_linux_client" {
  description = "Commande SSH pour se connecter au client Linux"
  value       = "ssh -i ${var.key_name}.pem ubuntu@${aws_instance.linux_client.public_ip}"
}
