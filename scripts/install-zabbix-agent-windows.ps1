# Script PowerShell pour installer l'agent Zabbix sur Windows

# Variables à configurer
$ZabbixServerIP = "<IP_DU_SERVEUR_ZABBIX>"
$ZabbixVersion = "6.0.24"
$DownloadURL = "https://cdn.zabbix.com/zabbix/binaries/stable/6.0/$ZabbixVersion/zabbix_agent-$ZabbixVersion-windows-amd64-openssl.msi"
$InstallPath = "C:\Program Files\Zabbix Agent"
$ConfigPath = "$InstallPath\zabbix_agentd.conf"

Write-Host "=========================================" -ForegroundColor Cyan
Write-Host "Installation de l'Agent Zabbix Windows" -ForegroundColor Cyan
Write-Host "=========================================" -ForegroundColor Cyan
Write-Host ""

# Téléchargement de l'agent
Write-Host "[1/4] Téléchargement de l'agent Zabbix..." -ForegroundColor Yellow
$InstallerPath = "$env:TEMP\zabbix_agent.msi"
Invoke-WebRequest -Uri $DownloadURL -OutFile $InstallerPath

# Installation silencieuse
Write-Host "[2/4] Installation de l'agent..." -ForegroundColor Yellow
Start-Process msiexec.exe -ArgumentList "/i `"$InstallerPath`" /quiet SERVER=$ZabbixServerIP SERVERACTIVE=$ZabbixServerIP HOSTNAME=$env:COMPUTERNAME" -Wait

# Configuration du pare-feu
Write-Host "[3/4] Configuration du pare-feu..." -ForegroundColor Yellow
New-NetFirewallRule -DisplayName "Zabbix Agent" -Direction Inbound -Protocol TCP -LocalPort 10050 -Action Allow

# Démarrage du service
Write-Host "[4/4] Démarrage du service..." -ForegroundColor Yellow
Start-Service "Zabbix Agent"
Set-Service "Zabbix Agent" -StartupType Automatic

# Vérification
Write-Host ""
Write-Host "=========================================" -ForegroundColor Green
Write-Host "Installation terminée!" -ForegroundColor Green
Write-Host "=========================================" -ForegroundColor Green
Write-Host ""
Write-Host "Statut du service:" -ForegroundColor Cyan
Get-Service "Zabbix Agent"
Write-Host ""
Write-Host "Configuration:" -ForegroundColor Cyan
Write-Host "- Server: $ZabbixServerIP"
Write-Host "- Hostname: $env:COMPUTERNAME"
Write-Host "- Port: 10050"
Write-Host ""
Write-Host "Prochaines étapes:" -ForegroundColor Yellow
Write-Host "1. Ajouter cet hôte dans l'interface Zabbix"
Write-Host "2. Utiliser le nom d'hôte: $env:COMPUTERNAME"
Write-Host "3. Vérifier la connexion (icône ZBX verte)"
Write-Host ""

# Nettoyage
Remove-Item $InstallerPath -Force
