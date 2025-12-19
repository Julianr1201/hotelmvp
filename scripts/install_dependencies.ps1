# Script para instalar dependencias de Portal Cautivo en OpenWRT
# Uso: ./scripts/install_dependencies.ps1

$ROUTER_IP = "192.168.1.1"
$USER = "root"

Write-Host "Instalando dependencias en $ROUTER_IP..." -ForegroundColor Cyan
Write-Host "Por favor, introduce la contraseña cuando se pida." -ForegroundColor Yellow

$commands = @(
    "opkg update",
    "opkg install coova-chilli kmod-tun ip-full",
    "uci set wireless.radio0.disabled='0'",
    "uci set wireless.radio0.country='MX'",
    "uci commit wireless",
    "wifi reload",
    "/etc/init.d/chilli restart",
    "ls /etc/init.d/chilli", 
    "logread | grep chilli"
)

$remote_command = $commands -join "; "

# Ejecutar SSH
ssh $USER@$ROUTER_IP "$remote_command"

Write-Host "`nComandos enviados." -ForegroundColor Green
