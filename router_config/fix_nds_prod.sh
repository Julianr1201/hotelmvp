#!/bin/sh
# Limpia Nodogsplash duplicado, quita TrustedMAC, reinicia portal
# Ejecutar en posadadelcobrerouter: sh /tmp/fix_nds_prod.sh

LAN_IP="192.168.8.1"
P1="216.150.1.129"
P2="216.150.16.129"

echo "=== Clean nodogsplash UCI ==="
uci -q delete nodogsplash
uci add nodogsplash nodogsplash
uci set nodogsplash.@nodogsplash[0].enabled='1'
uci set nodogsplash.@nodogsplash[0].fwhook_enabled='1'
uci set nodogsplash.@nodogsplash[0].gatewayname='Hotel Posada Del Cobre WiFi'
uci set nodogsplash.@nodogsplash[0].maxclients='250'
uci set nodogsplash.@nodogsplash[0].gatewayinterface='br-lan'
uci set nodogsplash.@nodogsplash[0].gatewayaddress="${LAN_IP}"
uci set nodogsplash.@nodogsplash[0].redirecturl='https://hotelposadadelcobre.com/'
uci set nodogsplash.@nodogsplash[0].sessiontimeout='86400'
uci set nodogsplash.@nodogsplash[0].preauthidletimeout='30'
uci set nodogsplash.@nodogsplash[0].authidletimeout='120'
uci set nodogsplash.@nodogsplash[0].checkinterval='60'
uci add_list nodogsplash.@nodogsplash[0].authenticated_users='allow all'
uci add_list nodogsplash.@nodogsplash[0].preauthenticated_users='allow tcp port 53'
uci add_list nodogsplash.@nodogsplash[0].preauthenticated_users='allow udp port 53'
uci add_list nodogsplash.@nodogsplash[0].preauthenticated_users="allow tcp port 443 to ${P1}"
uci add_list nodogsplash.@nodogsplash[0].preauthenticated_users="allow tcp port 80 to ${P1}"
uci add_list nodogsplash.@nodogsplash[0].preauthenticated_users="allow tcp port 443 to ${P2}"
uci add_list nodogsplash.@nodogsplash[0].preauthenticated_users="allow tcp port 80 to ${P2}"
uci add_list nodogsplash.@nodogsplash[0].preauthenticated_users='allow tcp port 443 to 76.76.21.21'
uci add_list nodogsplash.@nodogsplash[0].preauthenticated_users='allow tcp port 443 to 76.76.21.22'
uci add_list nodogsplash.@nodogsplash[0].users_to_router='allow tcp port 22'
uci add_list nodogsplash.@nodogsplash[0].users_to_router='allow tcp port 80'
uci add_list nodogsplash.@nodogsplash[0].users_to_router='allow tcp port 443'
uci add_list nodogsplash.@nodogsplash[0].users_to_router='allow tcp port 53'
uci add_list nodogsplash.@nodogsplash[0].users_to_router='allow udp port 53'
uci add_list nodogsplash.@nodogsplash[0].users_to_router='allow udp port 67'
uci add_list nodogsplash.@nodogsplash[0].users_to_router='allow tcp port 2050'
uci commit nodogsplash

mkdir -p /etc/nodogsplash/htdocs
cat > /etc/nodogsplash/htdocs/splash.html << 'SPLASH'
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>$gatewayname</title>
<meta http-equiv="Cache-Control" content="no-cache, no-store, must-revalidate">
<style>
  body{margin:0;min-height:100vh;background:#1a2e12;color:#fff;font-family:system-ui,sans-serif;
       display:flex;align-items:center;justify-content:center}
  .box{text-align:center;padding:2rem}
  a{color:#D4AF37}
</style>
</head>
<body>
<div class="box">
  <p>Redirigiendo al portal WiFi...</p>
  <p><a id="go" href="#">Toca aqui si no redirige</a></p>
</div>
<script>
(function () {
  var portal = "https://hotelposadadelcobre.com/wifi";
  var params = new URLSearchParams({
    authtarget: "$authtarget",
    tok: "$tok",
    gatewayname: "$gatewayname",
    gatewayaddress: "$gatewayaddress",
    clientip: "$clientip",
    clientmac: "$clientmac",
    redir: "$redir"
  });
  var url = portal + "?" + params.toString();
  document.getElementById("go").href = url;
  window.location.replace(url);
})();
</script>
</body>
</html>
SPLASH

# Ensure WiFi both bands
uci set wireless.MT7981_1_1.disabled='0'
uci set wireless.default_MT7981_1_1.ssid='Hotel Posada Del Cobre Wi-Fi'
uci set wireless.default_MT7981_1_1.encryption='none'
uci set wireless.default_MT7981_1_1.disabled='0'
uci set wireless.MT7981_1_2.disabled='0'
uci set wireless.default_MT7981_1_2.ssid='Hotel Posada Del Cobre Wi-Fi'
uci set wireless.default_MT7981_1_2.encryption='none'
uci set wireless.default_MT7981_1_2.disabled='0'
uci commit wireless
wifi reload 2>/dev/null || wifi up 2>/dev/null || true

/etc/init.d/nodogsplash stop 2>/dev/null
sleep 1
/etc/init.d/nodogsplash start
/etc/init.d/firewall restart 2>/dev/null || true

echo "=== STATUS ==="
uci show nodogsplash | head -25
ps w | grep nodogsplash | grep -v grep
ndsctl status 2>/dev/null | head -30
iwinfo 2>/dev/null | grep -E 'ESSID|Encryption'
ping -c 1 -W 2 8.8.8.8 2>&1 | tail -2
echo DONE
