# Runbook WiFi producción — solo router + portal Vercel

## Topología correcta

```
Starlink (router o bypass)
   │ cable WAN
   ▼
posadadelcobrerouter eth1 (WAN DHCP, típico 192.168.1.x)
   │
   ├─ br-lan / puertos LAN → 192.168.8.1/24
   └─ WiFi "Hotel Posada Del Cobre Wi-Fi" (2.4 + 5 GHz, abierta)
```

| Qué | Valor |
|-----|--------|
| Gateway hotel (LuCI / SSH) | `http://192.168.8.1` · `ssh root@192.168.8.1` |
| Portal huéspedes | https://hotelposadadelcobre.com/wifi |
| Splash local NDS | puerto `2050` (redirige al portal) |
| SSID | `Hotel Posada Del Cobre Wi-Fi` |

**Importante:** la LAN del hotel ya **no** es `192.168.1.1`. Si el cable del PC va a un puerto LAN del Posada, debes obtener IP `192.168.8.x`. Si ves `192.168.1.x` con gateway MAC `74:24:9f:…`, estás en Starlink.

## Flujo cautivo

1. Huésped se conecta al SSID abierto.
2. Nodogsplash intercepta y sirve `splash.html` → redirect a Vercel con `authtarget`, `tok`, `clientmac`, etc.
3. Formulario en `/wifi` → `POST /api/wifi/access` (guarda en Prisma).
4. El navegador del huésped abre `authtarget` (URL del gateway) → Internet liberado.

No hace falta PC local, OpenWISP ni FreeRADIUS para el login diario.

## Scripts canónicos (repo hotelmvp)

| Script | Uso |
|--------|-----|
| `router_config/prod_wifi_vercel.sh` | Primera config LAN/WAN/WiFi/NDS |
| `router_config/fix_nds_prod.sh` | Limpiar NDS duplicado, sin TrustedMAC, reiniciar portal |

Subir y ejecutar (desde un PC en `192.168.8.0/24`):

```powershell
# Ejemplo con scp/ssh interactivo
scp router_config/fix_nds_prod.sh root@192.168.8.1:/tmp/
ssh root@192.168.8.1 "sh /tmp/fix_nds_prod.sh"
```

## Cómo reconectar el PC al router del hotel

1. Cable Ethernet del PC → **puerto LAN** del Posada (no el WAN).
2. Starlink → cable al **WAN** (`eth1`) del Posada.
3. En Windows: `ipconfig /release` + `ipconfig /renew` en ese adaptador.
4. Debe salir IP `192.168.8.x`, gateway `192.168.8.1`.
5. Abrir http://192.168.8.1 (LuCI).

## Checklist E2E

- [ ] Router hace ping a `8.8.8.8` (WAN OK).
- [ ] Celular ve SSID en 2.4 y/o 5 GHz.
- [ ] Captive abre `hotelposadadelcobre.com/wifi?...authtarget=...`.
- [ ] Tras el formulario, Internet funciona.
- [ ] Registro aparece en base (`wifi_access` / export admin).

## Secretos

- Contraseña root del router: **no** en git; guardarla en un gestor de contraseñas.
- El script antiguo `ntCU8cLnLyS4uTy` en `router_config/*.ps1` está **obsoleto**.
