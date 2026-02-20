#!/bin/bash

source ../utils

_configure_zone_transfer() {
    local cfg=""
    if [ -f /etc/bind/named.conf.options ]; then
        cfg=/etc/bind/named.conf.options
    elif [ -f /etc/named.conf ]; then
        cfg=/etc/named.conf
    fi

    if [ -z "$cfg" ]; then
        warn "DNS config file not found"
        return
    fi

    if grep -q 'allow-transfer' "$cfg"; then
        sed -i 's/allow-transfer.*/allow-transfer { none; };/' "$cfg"
    else
        echo 'allow-transfer { none; };' >> "$cfg"
    fi

    systemctl restart bind9 2>/dev/null || systemctl restart named 2>/dev/null || true
    ok "configured allow-transfer restriction in $cfg"
}


ubuntu2004() {
    _configure_zone_transfer
}

ubuntu2404() {
    ubuntu2004
}

run
