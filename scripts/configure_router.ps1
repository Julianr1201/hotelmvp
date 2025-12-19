# Script para configurar OpenWISP en OpenWRT automáticamente
# Uso: ./scripts/configure_router.ps1

$ROUTER_IP = "192.168.1.1"
$USER = "root"
$URL = "https://red.hotelposadadelcobre.com"
$UUID = "08cf99c8-8d28-472c-b599-8ba303b21925"
$SECRET = "CJOteYDHeJznq9P2SXwP6elsmnvXlMWA"

Write-Host "Configurando Router OpenWRT en $ROUTER_IP..." -ForegroundColor Cyan
Write-Host "URL: $URL"
Write-Host "UUID: $UUID"
Write-Host "Secret: $SECRET"
Write-Host "`nPor favor, introduce la contraseña del router cuando se te pida (probablemente varias veces)." -ForegroundColor Yellow

# Comandos a ejecutar
$commands = @(
    "opkg update",
    "opkg install openwisp-config openwisp-monitoring",
    "uci set openwisp.http.url='$URL'",
    "uci set openwisp.http.organization_uuid='$UUID'",
    "uci set openwisp.http.shared_secret='$SECRET'",
    "uci set openwisp.http.verify_ssl='0'",
    "uci set openwisp.http.consistent_key='1'",
    "uci set openwisp.http.mac_address_interface='br-lan'",
    "uci commit openwisp",
    "/etc/init.d/openwisp_config restart",
    "/etc/init.d/openwisp_monitoring restart",
    "logread | grep openwisp"
)

# Unir comandos en una sola ejecución SSH para minimizar prompts de contraseña
$remote_command = $commands -join "; "

# Ejecutar
ssh $USER@$ROUTER_IP "$remote_command"

Write-Host "`nConfiguración enviada. Verifica los logs arriba para confirmar 'Registration successful'." -ForegroundColor Green
