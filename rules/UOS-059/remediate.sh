#!/bin/bash

source ../utils

ubuntu2404() {
    if [ ! -f /etc/snmp/snmpd.conf ]; then
        ok "snmpd.conf not found"
        return
    fi

    sed -i '/^[[:space:]]*rocommunity/s/^/# /' /etc/snmp/snmpd.conf
    sed -i '/^[[:space:]]*rwcommunity/s/^/# /' /etc/snmp/snmpd.conf

    if ! grep -q '^[[:space:]]*createUser' /etc/snmp/snmpd.conf; then
        cat >> /etc/snmp/snmpd.conf <<'EOC'
# Configure SNMPv3 user with strong credentials before enabling service.
# createUser myuser SHA <auth-pass> AES <priv-pass>
# rouser myuser
EOC
        warn "SNMPv3 template added. set real credentials manually"
    fi

    systemctl restart snmpd 2>/dev/null || true
}

run
