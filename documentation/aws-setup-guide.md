# Guide de Configuration AWS

## 1. Préparation du Learner Lab

### Accès au Learner Lab
1. Connectez-vous à votre compte AWS Academy
2. Accédez au module Learner Lab
3. Cliquez sur "Start Lab" (attendez que le voyant passe au vert)
4. Cliquez sur "AWS" pour accéder à la console AWS

### Récupération des Credentials

#### Option 1: Via AWS Details
1. Cliquez sur "AWS Details" dans le Learner Lab
2. Cliquez sur "Show" à côté de "AWS CLI"
3. Copiez les trois lignes (Access Key, Secret Key, Session Token)

#### Option 2: Télécharger le fichier credentials
1. Cliquez sur "Download PEM"
2. Cliquez sur "Download credentials"

### Configuration AWS CLI

```bash
# Configuration manuelle
aws configure

# Ou copiez les credentials depuis AWS Details
mkdir -p ~/.aws
cat > ~/.aws/credentials << EOF
[default]
aws_access_key_id = VOTRE_ACCESS_KEY
aws_secret_access_key = VOTRE_SECRET_KEY
aws_session_token = VOTRE_SESSION_TOKEN
EOF

cat > ~/.aws/config << EOF
[default]
region = us-east-1
output = json
EOF
```

### Vérification
```bash
# Tester la connexion
aws sts get-caller-identity
aws ec2 describe-regions --region us-east-1
```

## 2. Création de la Clé SSH

```bash
# Créer une clé SSH pour les instances EC2
aws ec2 create-key-pair \
    --key-name zabbix-key \
    --query 'KeyMaterial' \
    --output text > zabbix-key.pem

# Sécuriser la clé
chmod 400 zabbix-key.pem

# Vérifier
aws ec2 describe-key-pairs --key-names zabbix-key
```

## 3. Déploiement avec Terraform

### Initialisation
```bash
cd terraform/
terraform init
```

### Planification
```bash
# Voir ce qui sera créé
terraform plan

# Ou avec des variables personnalisées
terraform plan -var="student_name=VotreNom"
```

### Déploiement
```bash
# Déployer l'infrastructure
terraform apply

# Ou en mode automatique (sans confirmation)
terraform apply -auto-approve
```

### Récupération des IPs
```bash
# Afficher toutes les outputs
terraform output

# IP du serveur Zabbix
terraform output zabbix_server_public_ip

# Commande SSH prête à utiliser
terraform output ssh_command_zabbix
```

## 4. Connexion aux Instances

### Serveur Zabbix (Ubuntu)
```bash
ssh -i zabbix-key.pem ubuntu@<IP_PUBLIQUE_ZABBIX>
```

### Client Linux (Ubuntu)
```bash
ssh -i zabbix-key.pem ubuntu@<IP_PUBLIQUE_LINUX>
```

### Client Windows
1. Récupérer le mot de passe:
```bash
aws ec2 get-password-data \
    --instance-id <ID_INSTANCE_WINDOWS> \
    --priv-launch-key zabbix-key.pem
```

2. Se connecter via RDP:
   - Host: `<IP_PUBLIQUE_WINDOWS>`
   - Username: `Administrator`
   - Password: (celui récupéré ci-dessus)

## 5. Gestion des Ressources

### Arrêter les instances (économiser le budget)
```bash
# Via Terraform
terraform destroy

# Ou via AWS CLI (arrêter seulement)
aws ec2 stop-instances --instance-ids <ID_INSTANCE>

# Redémarrer plus tard
aws ec2 start-instances --instance-ids <ID_INSTANCE>
```

### Surveillance du budget
1. Console AWS → Billing Dashboard
2. Vérifier la barre de consommation du Lab
3. **Important**: Ne pas dépasser 50$

## 6. Résolution des Problèmes Courants

### Erreur: Insufficient capacity
```
Solution: Essayez une autre zone de disponibilité
terraform apply -var="availability_zone=us-east-1b"
```

### Erreur: Unauthorized operation
```
Solution: Vérifiez que votre session Lab est active (voyant vert)
Refresh vos credentials AWS
```

### Les instances ne démarrent pas
```
Solution: Vérifiez les limites de votre Lab
- Type d'instance: t3.medium ou t3.large uniquement
- Région: us-east-1 obligatoire
```

## 7. Checklist de Sécurité

- [ ] Clé SSH sécurisée (chmod 400)
- [ ] Credentials AWS non commitées dans Git
- [ ] Security Groups configurés correctement
- [ ] Budget surveillé régulièrement
- [ ] Instances arrêtées quand non utilisées

## 8. Ressources Utiles

- [AWS EC2 Documentation](https://docs.aws.amazon.com/ec2/)
- [Terraform AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS Academy Support](https://awsacademy.instructure.com/)
