#!/bin/bash
# Script d'installation automatique du serveur Zabbix avec Docker

set -e

echo "========================================="
echo "Installation du Serveur Zabbix avec Docker"
echo "========================================="

# Mise à jour du système
echo "[1/5] Mise à jour du système..."
sudo apt-get update && sudo apt-get upgrade -y

# Installation Docker
echo "[2/5] Installation de Docker..."
if ! command -v docker &> /dev/null; then
    curl -fsSL https://get.docker.com -o get-docker.sh
    sudo sh get-docker.sh
    sudo usermod -aG docker $USER
    rm get-docker.sh
else
    echo "Docker est déjà installé"
fi

# Installation Docker Compose
echo "[3/5] Installation de Docker Compose..."
if ! command -v docker-compose &> /dev/null; then
    sudo apt-get install -y docker-compose
else
    echo "Docker Compose est déjà installé"
fi

# Démarrage de Docker
echo "[4/5] Démarrage de Docker..."
sudo systemctl enable docker
sudo systemctl start docker

# Création du répertoire Zabbix
echo "[5/5] Configuration de Zabbix..."
mkdir -p ~/zabbix
cd ~/zabbix

# Téléchargement du docker-compose.yml
echo "Téléchargement de la configuration Docker Compose..."
# Vous devrez copier le fichier docker-compose.yml ici

echo ""
echo "========================================="
echo "Installation terminée!"
echo "========================================="
echo ""
echo "Prochaines étapes:"
echo "1. Copiez le fichier docker-compose.yml dans ~/zabbix/"
echo "2. Lancez: docker-compose up -d"
echo "3. Attendez 2-3 minutes que les conteneurs démarrent"
echo "4. Accédez à Zabbix: http://$(curl -s ifconfig.me)"
echo "   - Username: Admin"
echo "   - Password: zabbix"
echo ""
echo "Pour vérifier l'état: docker-compose ps"
echo "Pour voir les logs: docker-compose logs -f"
echo ""
