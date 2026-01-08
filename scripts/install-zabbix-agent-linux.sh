#!/bin/bash
# Script d'installation de l'agent Zabbix sur Linux

set -e

# Variables à configurer
ZABBIX_SERVER_IP="<IP_DU_SERVEUR_ZABBIX>"
HOSTNAME=$(hostname)

echo "========================================="
echo "Installation de l'Agent Zabbix Linux"
echo "========================================="

# Installation du dépôt Zabbix
echo "[1/4] Ajout du dépôt Zabbix..."
wget https://repo.zabbix.com/zabbix/6.0/ubuntu/pool/main/z/zabbix-release/zabbix-release_6.0-4+ubuntu22.04_all.deb
sudo dpkg -i zabbix-release_6.0-4+ubuntu22.04_all.deb
sudo apt-get update

# Installation de l'agent
echo "[2/4] Installation de l'agent Zabbix..."
sudo apt-get install -y zabbix-agent

# Configuration de l'agent
echo "[3/4] Configuration de l'agent..."
sudo sed -i "s/Server=127.0.0.1/Server=$ZABBIX_SERVER_IP/" /etc/zabbix/zabbix_agentd.conf
sudo sed -i "s/ServerActive=127.0.0.1/ServerActive=$ZABBIX_SERVER_IP/" /etc/zabbix/zabbix_agentd.conf
sudo sed -i "s/Hostname=Zabbix server/Hostname=$HOSTNAME/" /etc/zabbix/zabbix_agentd.conf

# Démarrage de l'agent
echo "[4/4] Démarrage de l'agent..."
sudo systemctl restart zabbix-agent
sudo systemctl enable zabbix-agent

# Vérification du statut
echo ""
echo "========================================="
echo "Installation terminée!"
echo "========================================="
echo ""
echo "Statut de l'agent:"
sudo systemctl status zabbix-agent --no-pager
echo ""
echo "Configuration:"
echo "- Server: $ZABBIX_SERVER_IP"
echo "- Hostname: $HOSTNAME"
echo ""
echo "Prochaines étapes:"
echo "1. Ajouter cet hôte dans l'interface Zabbix"
echo "2. Utiliser le nom d'hôte: $HOSTNAME"
echo "3. Vérifier la connexion (icône ZBX verte)"
echo ""
