#!/bin/bash

source ../utils

_find_dns_cfg() {
    if [ -f /etc/bind/named.conf.options ]; then
        echo /etc/bind/named.conf.options
    elif [ -f /etc/named.conf ]; then
        echo /etc/named.conf
    fi
}

ubuntu2404() {
    cfg=$(_find_dns_cfg)
    if [ -z "$cfg" ]; then
        warn "dns config not found"
        return
    fi

    if grep -q 'allow-update' "$cfg"; then
        sed -i 's/allow-update.*/allow-update { none; };/' "$cfg"
    else
        echo 'allow-update { none; };' >> "$cfg"
    fi

    systemctl restart bind9 2>/dev/null || systemctl restart named 2>/dev/null || true
    ok "configured allow-update { none; } in $cfg"
}

run
