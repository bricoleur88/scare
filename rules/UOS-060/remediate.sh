#!/bin/bash

source ../utils

_harden_snmp_community() {
    local cfg=/etc/snmp/snmpd.conf

    if [ ! -f "$cfg" ]; then
        warn "snmpd.conf not found"
        return
    fi

    sed -i 's/^\s*rocommunity\s\+public\b/# &/g' "$cfg"
    sed -i 's/^\s*rwcommunity\s\+private\b/# &/g' "$cfg"

    if ! egrep -q '^\s*rocommunity\s+[^#[:space:]]+' "$cfg"; then
        echo 'rocommunity scatSecureCommunity' >> "$cfg"
    fi

    chmod 640 "$cfg"
    chown root:root "$cfg"
    systemctl restart snmpd 2>/dev/null || true
    ok "SNMP community string hardened"
}


ubuntu2004() {
    _harden_snmp_community
}

ubuntu2404() {
    ubuntu2004
}

run
