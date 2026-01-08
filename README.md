# Projet Zabbix AWS - Supervision Centralisée

## 👨‍🎓 Informations du Projet
- **Étudiant**: [Votre Nom]
- **Encadrant**: Prof. Azeddine KHIAT
- **Année**: 2025/2026
- **Filière**: [Votre Filière]

## 📋 Description
Déploiement d'une infrastructure de monitoring centralisée sur AWS utilisant Zabbix conteneurisé (Docker) pour surveiller un parc hybride (Linux & Windows).

## 🏗️ Architecture

### Infrastructure AWS
- **Région**: us-east-1 (N. Virginia)
- **VPC**: 1 VPC avec sous-réseau public
- **Instances EC2**:
  - Serveur Zabbix: t3.large (Ubuntu) avec Docker
  - Client Linux: t3.medium (Ubuntu)
  - Client Windows: t3.large (Windows Server)

### Security Groups
- **Port 80/443**: Zabbix Web Interface
- **Port 10050/10051**: Zabbix Agents
- **Port 22**: SSH (Linux)
- **Port 3389**: RDP (Windows)

## 📁 Structure du Projet
```
.
├── terraform/              # Configuration Terraform (IaC)
├── docker-configs/         # Docker Compose et configs Zabbix
├── scripts/               # Scripts d'installation et automation
├── diagrams/              # Diagrammes d'architecture
├── documentation/         # Documentation complète
├── screenshots/           # Captures d'écran du projet
└── README.md             # Ce fichier
```

## 🚀 Déploiement

### Prérequis
- AWS Learner Lab account
- Terraform 1.14+
- AWS CLI v2
- Docker & Docker Compose

### Étapes d'Installation

#### 1. Configuration AWS
```bash
# Configurer les credentials AWS depuis Learner Lab
aws configure
# Région: us-east-1
```

#### 2. Déploiement Infrastructure
```bash
cd terraform/
terraform init
terraform plan
terraform apply
```

#### 3. Installation Zabbix Server
```bash
# Se connecter au serveur Zabbix
ssh -i votre-clef.pem ubuntu@<IP-PUBLIC-ZABBIX>

# Lancer les conteneurs Docker
cd /opt/zabbix
docker-compose up -d
```

#### 4. Configuration des Agents
Voir [documentation/agents-setup.md](documentation/agents-setup.md)

## 📊 Monitoring

Accès à l'interface Zabbix:
- URL: `http://<IP-PUBLIC-ZABBIX>/`
- Username: Admin
- Password: zabbix

## 📝 Livrables
- ✅ Rapport PDF complet avec captures d'écran
- ✅ Dépôt GitHub avec documentation
- ✅ Vidéo de démonstration (5-10 min)

## 📸 Captures d'Écran
Toutes les captures d'écran sont disponibles dans le dossier [screenshots/](screenshots/)

## ⚠️ Limitations Learner Lab
- Budget: 50$ max
- Instances: t3.medium/t3.large uniquement
- Région: us-east-1 obligatoire
- **Important**: Arrêter les instances quand vous ne travaillez pas!

## 📚 Ressources
- [Documentation Zabbix](https://www.zabbix.com/documentation/current/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS Documentation](https://docs.aws.amazon.com/)

## 🔗 Contact
Pour toute question, contactez: [votre-email@example.com]
