#!/bin/sh
# Fix NDS walled garden + splash (FAS Vercel)
# sh /tmp/fix_nds_prod.sh

LAN_IP="192.168.8.1"

echo "=== Rebuild nodogsplash ==="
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
# Allow HTTP/S before auth so Vercel portal can load (CDN IPs change)
uci add_list nodogsplash.@nodogsplash[0].preauthenticated_users='allow tcp port 80'
uci add_list nodogsplash.@nodogsplash[0].preauthenticated_users='allow tcp port 443'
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
<title>Hotel WiFi</title>
<meta http-equiv="Cache-Control" content="no-cache, no-store, must-revalidate">
<style>
body{margin:0;min-height:100vh;background:#1a2e12;color:#fff;font-family:system-ui,sans-serif;display:flex;align-items:center;justify-content:center}
.box{text-align:center;padding:2rem}a{color:#D4AF37}
</style>
</head>
<body>
<div class="box">
<p>Redirigiendo al portal WiFi...</p>
<p><a id="go" href="#">Toca aqui si no redirige</a></p>
</div>
<script>
(function () {
  function dec(s) {
    return String(s || "")
      .replace(/&amp;/g, "&")
      .replace(/&lt;/g, "<")
      .replace(/&gt;/g, ">")
      .replace(/&quot;/g, "\"")
      .replace(/&#39;/g, "'");
  }
  var authtarget = dec("$authtarget");
  var tok = dec("$tok");
  var clientip = dec("$clientip");
  var clientmac = dec("$clientmac");
  var redir = dec("$redir");
  var gatewayname = dec("$gatewayname");
  var params = new URLSearchParams();
  params.set("authtarget", authtarget);
  params.set("tok", tok);
  params.set("gatewayname", gatewayname);
  params.set("gatewayaddress", "192.168.8.1");
  params.set("clientip", clientip);
  params.set("clientmac", clientmac);
  params.set("redir", redir);
  var url = "https://hotelposadadelcobre.com/wifi?" + params.toString();
  document.getElementById("go").href = url;
  window.location.replace(url);
})();
</script>
</body>
</html>
SPLASH

uci set wireless.MT7981_1_1.disabled='0'
uci set wireless.default_MT7981_1_1.ssid='Hotel Posada Del Cobre Wi-Fi'
uci set wireless.default_MT7981_1_1.encryption='none'
uci set wireless.default_MT7981_1_1.disabled='0'
uci set wireless.MT7981_1_2.disabled='0'
uci set wireless.default_MT7981_1_2.ssid='Hotel Posada Del Cobre Wi-Fi'
uci set wireless.default_MT7981_1_2.encryption='none'
uci set wireless.default_MT7981_1_2.disabled='0'
uci commit wireless
wifi reload 2>/dev/null || true

/etc/init.d/nodogsplash stop 2>/dev/null
sleep 1
/etc/init.d/firewall restart 2>/dev/null || true
/etc/init.d/nodogsplash start
sleep 1
echo "=== NDS ==="
uci show nodogsplash | head -20
ps w | grep nodogsplash | grep -v grep
ndsctl status 2>/dev/null | head -25
echo DONE
