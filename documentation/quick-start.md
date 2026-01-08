# 🚀 Guide de Démarrage Rapide

## Étape 1: Configurer AWS Credentials

### A. Démarrer votre Learner Lab
1. Allez sur AWS Academy
2. Cliquez sur "Start Lab" → Attendez le voyant vert ⚫→🟢
3. Cliquez sur "AWS Details"
4. Cliquez sur "Show" à côté de "AWS CLI:"

### B. Copier les credentials
Vous verrez 3 lignes comme:
```
aws_access_key_id=ASIAX...
aws_secret_access_key=abc123...
aws_session_token=FwoGZ...
```

### C. Configurer sur votre machine
```bash
# Créer le fichier credentials
mkdir -p ~/.aws
nano ~/.aws/credentials
```

Collez-y:
```ini
[default]
aws_access_key_id = VOTRE_ACCESS_KEY_ICI
aws_secret_access_key = VOTRE_SECRET_KEY_ICI
aws_session_token = VOTRE_SESSION_TOKEN_ICI
```

Créez aussi le fichier config:
```bash
nano ~/.aws/config
```

Contenu:
```ini
[default]
region = us-east-1
output = json
```

### D. Vérifier
```bash
aws sts get-caller-identity
```

Si ça affiche des infos JSON → ✅ C'est bon!

---

## Étape 2: Créer la Clé SSH

```bash
cd ~/Documents/School/KhiatSec/projet

# Créer la clé
aws ec2 create-key-pair \
    --key-name zabbix-key \
    --query 'KeyMaterial' \
    --output text > zabbix-key.pem

# Sécuriser
chmod 400 zabbix-key.pem

# Vérifier
ls -l zabbix-key.pem
```

---

## Étape 3: Déployer avec Terraform

```bash
cd terraform/

# Initialiser (première fois seulement)
terraform init

# Voir ce qui va être créé
terraform plan

# Créer l'infrastructure (environ 3-5 minutes)
terraform apply
# Tapez "yes" quand demandé
```

### Récupérer les IPs
```bash
# Toutes les infos
terraform output

# Juste l'IP Zabbix
terraform output zabbix_server_public_ip
```

---

## Étape 4: Installer Zabbix Server

```bash
# Se connecter au serveur
ZABBIX_IP=$(terraform output -raw zabbix_server_public_ip)
ssh -i ../zabbix-key.pem ubuntu@$ZABBIX_IP
```

Une fois connecté sur le serveur:
```bash
# Installer Docker
sudo apt update
sudo apt install -y docker.io docker-compose
sudo systemctl start docker

# Créer le dossier Zabbix
mkdir -p ~/zabbix
cd ~/zabbix

# Créer le fichier docker-compose.yml
nano docker-compose.yml
# Copiez le contenu de: ../docker-configs/docker-compose.yml

# Démarrer Zabbix
sudo docker-compose up -d

# Vérifier (attendre 2-3 minutes)
sudo docker-compose ps
```

### Accéder à Zabbix
Ouvrez votre navigateur: `http://<IP_PUBLIQUE_ZABBIX>`
- Username: **Admin**
- Password: **zabbix**

---

## Étape 5: Installer les Agents

### Client Linux
```bash
# SSH vers le client Linux
LINUX_IP=$(terraform output -raw linux_client_public_ip)
ssh -i ../zabbix-key.pem ubuntu@$LINUX_IP
```

Sur le client Linux:
```bash
# Récupérer le script
wget https://repo.zabbix.com/zabbix/6.0/ubuntu/pool/main/z/zabbix-release/zabbix-release_6.0-4+ubuntu22.04_all.deb
sudo dpkg -i zabbix-release_6.0-4+ubuntu22.04_all.deb
sudo apt update
sudo apt install -y zabbix-agent

# Configurer
sudo nano /etc/zabbix/zabbix_agentd.conf
# Changez:
# Server=<IP_PRIVEE_ZABBIX>
# ServerActive=<IP_PRIVEE_ZABBIX>
# Hostname=Linux-Client

# Démarrer
sudo systemctl restart zabbix-agent
sudo systemctl enable zabbix-agent
```

### Client Windows
1. RDP vers Windows: `<IP_PUBLIQUE_WINDOWS>`
2. Télécharger Zabbix Agent: https://www.zabbix.com/download_agents
3. Installer et configurer avec l'IP privée du serveur Zabbix

---

## Étape 6: Ajouter les Hosts dans Zabbix

1. Interface Zabbix → **Configuration** → **Hosts**
2. Cliquez **Create host**
3. Remplissez:
   - Host name: `Linux-Client`
   - Groups: `Linux servers`
   - Agent interface: `<IP_PRIVEE_LINUX>:10050`
4. Onglet **Templates**: Ajoutez "Linux by Zabbix agent"
5. **Add**

Répétez pour Windows avec "Windows by Zabbix agent"

---

## Étape 7: Vérifier

1. **Monitoring** → **Hosts**
2. Vérifiez que les icônes ZBX sont vertes ✅
3. **Monitoring** → **Latest data** → Voir les métriques

---

## 📸 Pour votre Rapport

Prenez des captures d'écran de:
1. Console AWS avec les 3 instances "Running"
2. Interface Zabbix avec login
3. Hosts avec ZBX vert
4. Graphiques de monitoring (CPU, RAM)
5. Terraform output avec les IPs

---

## ⚠️ Quand Vous Avez Fini

```bash
# Arrêter les instances (économiser le budget)
cd terraform/
terraform destroy
# Tapez "yes"
```

Ou juste les arrêter:
```bash
aws ec2 stop-instances --instance-ids \
    $(terraform output -raw zabbix_server_id) \
    $(terraform output -raw linux_client_id) \
    $(terraform output -raw windows_client_id)
```

---

## 🆘 Problèmes Courants

**Connection timeout SSH?**
→ Attendez 1-2 minutes après `terraform apply`

**Docker ne démarre pas?**
→ `sudo systemctl status docker`

**ZBX rouge dans Zabbix?**
→ Vérifiez les Security Groups et l'IP du serveur dans la config

**Budget dépassé?**
→ Arrêtez les instances immédiatement!
