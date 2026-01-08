# Guide de Dépannage - Connexion Zabbix Agent

## Problème: Impossible de contacter l'agent Linux depuis le serveur Zabbix

### Diagnostic Actuel
- Serveur Zabbix: 10.0.1.253 (3.234.140.253)
- Client Linux: 10.0.1.247 (3.237.179.222)
- Symptôme: Ping ne fonctionne pas (normal, ICMP non autorisé)

---

## ÉTAPE 1: Installer l'Agent Zabbix sur le Client Linux

Depuis votre machine locale, connectez-vous au client Linux:

```bash
# Sur votre machine locale (pas depuis le serveur Zabbix)
cd ~/Documents/School/KhiatSec/projet
ssh -i zabbix-key.pem ubuntu@3.237.179.222
```

Une fois connecté au client Linux, installez l'agent:

```bash
# Installation du dépôt Zabbix
wget https://repo.zabbix.com/zabbix/6.0/ubuntu/pool/main/z/zabbix-release/zabbix-release_6.0-4+ubuntu22.04_all.deb
sudo dpkg -i zabbix-release_6.0-4+ubuntu22.04_all.deb
sudo apt update

# Installation de l'agent
sudo apt install -y zabbix-agent

# Configuration de l'agent
sudo nano /etc/zabbix/zabbix_agentd.conf
```

Modifiez ces 3 lignes dans le fichier:
```ini
Server=10.0.1.253
ServerActive=10.0.1.253
Hostname=Linux-Client
```

Redémarrez l'agent:
```bash
sudo systemctl restart zabbix-agent
sudo systemctl enable zabbix-agent
sudo systemctl status zabbix-agent
```

---

## ÉTAPE 2: Ajouter la règle ICMP au Security Group (pour le diagnostic)

Sur votre machine locale:

```bash
cd ~/Documents/School/KhiatSec/projet/terraform

# Ajouter règle ICMP au Security Group Linux Client
aws ec2 authorize-security-group-ingress \
    --group-id sg-014b4bb932c3af395 \
    --protocol icmp \
    --port -1 \
    --source-group sg-0b36c1207de89a194

# Vérifier que le port 10050 est bien ouvert
aws ec2 describe-security-groups \
    --group-ids sg-014b4bb932c3af395 \
    --query 'SecurityGroups[0].IpPermissions'
```

---

## ÉTAPE 3: Tester la Connexion

Depuis le serveur Zabbix (où vous êtes actuellement):

```bash
# Tester le port 10050
telnet 10.0.1.247 10050
# Si ça se connecte, c'est bon! Tapez Ctrl+] puis quit

# Tester avec zabbix_get (si installé)
zabbix_get -s 10.0.1.247 -k agent.ping
# Devrait retourner "1" si l'agent répond
```

---

## ÉTAPE 4: Vérifier les Logs

Sur le client Linux:
```bash
sudo tail -f /var/log/zabbix/zabbix_agentd.log
```

Sur le serveur Zabbix:
```bash
sudo docker logs zabbix-server | grep 10.0.1.247
```

---

## ÉTAPE 5: Ajouter l'Hôte dans Zabbix Web Interface

1. Accédez à: http://3.234.140.253
2. Login: Admin / zabbix
3. Configuration → Hosts → Create host
4. Remplissez:
   - Host name: `Linux-Client`
   - Groups: `Linux servers`
   - Agent interface: `10.0.1.247:10050`
5. Onglet Templates: Ajouter "Linux by Zabbix agent"
6. Cliquez sur "Add"

Attendez 1-2 minutes, puis vérifiez Monitoring → Hosts pour voir l'icône ZBX verte.

---

## PROBLÈME RÉSOLU?

Si après ces étapes, le ping fonctionne et l'agent répond:
- ✅ ICMP autorisé
- ✅ Port 10050 accessible
- ✅ Agent Zabbix installé et configuré
- ✅ Service démarré

Si ça ne fonctionne toujours pas:
- Vérifier que les Security Groups sont bien associés aux instances
- Vérifier que l'agent écoute sur 0.0.0.0 et pas seulement 127.0.0.1
- Vérifier les logs pour les erreurs de connexion
