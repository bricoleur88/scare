#!/bin/bash

source ../utils

ubuntu2404() {
    if [ ! -f /etc/snmp/snmpd.conf ]; then
        ok "snmpd.conf not found"
        return
    fi

    awk '
    /^[[:space:]]*rocommunity[[:space:]]+[^[:space:]]+[[:space:]]*$/ {print $0 " 127.0.0.1"; next}
    /^[[:space:]]*rwcommunity[[:space:]]+[^[:space:]]+[[:space:]]*$/ {print $0 " 127.0.0.1"; next}
    {print}
    ' /etc/snmp/snmpd.conf > /etc/snmp/snmpd.conf.tmp && mv /etc/snmp/snmpd.conf.tmp /etc/snmp/snmpd.conf

    if ! egrep -q '^[[:space:]]*(com2sec|rocommunity|rwcommunity)\s+[^[:space:]]+\s+[^[:space:]]+' /etc/snmp/snmpd.conf; then
        cat >> /etc/snmp/snmpd.conf <<'EOC'
# Access control example (local only)
rocommunity secureCommunity 127.0.0.1
EOC
    fi

    systemctl restart snmpd 2>/dev/null || true
    ok "snmp access control baseline configured"
}

run
