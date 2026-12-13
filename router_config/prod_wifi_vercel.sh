#!/bin/sh
# Produccion WiFi: LAN 192.168.8.1 + Nodogsplash -> portal Vercel

SSID="Hotel Posada Del Cobre Wi-Fi"
LAN_IP="192.168.8.1"
P1="216.150.1.129"
P2="216.150.16.129"

echo "=== [1/5] Network LAN ${LAN_IP}/24 ==="
uci set network.lan.proto='static'
uci set network.lan.ipaddr="${LAN_IP}"
uci set network.lan.netmask='255.255.255.0'
uci set network.wan.device='eth1'
uci set network.wan.proto='dhcp'
uci set network.wan.mtu='1500'
uci -q delete network.wan.dns
uci add_list network.wan.dns='1.1.1.1'
uci add_list network.wan.dns='8.8.8.8'
uci commit network

echo "=== [2/5] WiFi 2.4 + 5 GHz ==="
uci set wireless.MT7981_1_1.disabled='0'
uci set wireless.MT7981_1_1.country='MX'
uci set wireless.default_MT7981_1_1.device='MT7981_1_1'
uci set wireless.default_MT7981_1_1.network='lan'
uci set wireless.default_MT7981_1_1.mode='ap'
uci set wireless.default_MT7981_1_1.ssid="${SSID}"
uci set wireless.default_MT7981_1_1.encryption='none'
uci -q delete wireless.default_MT7981_1_1.key
uci set wireless.default_MT7981_1_1.disabled='0'
uci set wireless.MT7981_1_2.disabled='0'
uci set wireless.MT7981_1_2.country='MX'
uci set wireless.default_MT7981_1_2.device='MT7981_1_2'
uci set wireless.default_MT7981_1_2.network='lan'
uci set wireless.default_MT7981_1_2.mode='ap'
uci set wireless.default_MT7981_1_2.ssid="${SSID}"
uci set wireless.default_MT7981_1_2.encryption='none'
uci -q delete wireless.default_MT7981_1_2.key
uci set wireless.default_MT7981_1_2.disabled='0'
uci commit wireless

echo "=== [3/5] Nodogsplash -> Vercel ==="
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

echo "=== [4/5] DHCP options ==="
uci -q delete dhcp.lan.dhcp_option
uci add_list dhcp.lan.dhcp_option="3,${LAN_IP}"
uci add_list dhcp.lan.dhcp_option="6,${LAN_IP}"
uci commit dhcp

echo "=== [5/5] Queue network restart ==="
/etc/init.d/nodogsplash stop 2>/dev/null
wifi reload 2>/dev/null || wifi up 2>/dev/null || true
nohup sh -c 'sleep 2; /etc/init.d/network restart; sleep 6; /etc/init.d/dnsmasq restart; /etc/init.d/firewall restart; /etc/init.d/nodogsplash start; ifup wan; echo DONE > /tmp/prod_wifi_applied' >/tmp/prod_wifi_apply.log 2>&1 &
echo "OK queued. New LAN ${LAN_IP}"
