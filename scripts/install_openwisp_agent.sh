#!/bin/sh
echo "=== INSTALLING OPENWISP AGENT ==="
opkg update
# Install core OpenWISP packages
opkg install openwisp-config openwisp-monitoring

echo "=== CONFIGURING AGENT ==="
# Helper function to ensure config file exists
touch /etc/config/openwisp

uci set openwisp.http.url='https://red.hotelposadadelcobre.com'
uci set openwisp.http.verify_ssl='0'
uci set openwisp.http.uuid='e63e38f4-dd4d-40d1-b892-0e46eef8b37f'
uci set openwisp.http.key='simplekey1234567890'
uci set openwisp.http.interval='30'
uci set openwisp.http.enabled='1'

# Configure Monitoring
uci set openwisp.monitoring.enabled='1'
uci set openwisp.monitoring.interval='30'

echo "=== COMMITTING & STARTING ==="
uci commit openwisp
/etc/init.d/openwisp_config enable
/etc/init.d/openwisp_config restart
/etc/init.d/openwisp_monitoring enable
/etc/init.d/openwisp_monitoring restart

echo "DONE. Agent Installed."
