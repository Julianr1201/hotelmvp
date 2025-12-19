# Script para descargar logs completos
# Uso: ./scripts/get_diagnostics.ps1

$ROUTER_IP = "192.168.1.1"
$USER = "root"

Write-Host "Generando logs en router..." -ForegroundColor Cyan
$cmds = "echo '=== WIRELESS ===' > /tmp/diag.txt; cat /etc/config/wireless >> /tmp/diag.txt; echo '=== NETWORK ===' >> /tmp/diag.txt; cat /etc/config/network >> /tmp/diag.txt; echo '=== LOGS ===' >> /tmp/diag.txt; logread >> /tmp/diag.txt"

ssh $USER@$ROUTER_IP "$cmds"

Write-Host "Descargando logs..." -ForegroundColor Cyan
scp $USER@$ROUTER_IP:/tmp/diag.txt ./router_diag.txt

Write-Host "Listo. Ver ./router_diag.txt" -ForegroundColor Green
