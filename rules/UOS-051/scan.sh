#!/bin/bash

source ../utils

_find_dns_cfg() {
    if [ -f /etc/bind/named.conf.options ]; then
        echo /etc/bind/named.conf.options
    elif [ -f /etc/named.conf ]; then
        echo /etc/named.conf
    fi
}

_check_allow_update() {
    cfg=$(_find_dns_cfg)
    if [ -z "$cfg" ]; then
        ok "dns config not found (service unused)"
        return
    fi

    if egrep -q 'allow-update\s*\{\s*any\s*;\s*\};' "$cfg"; then
        not_ok "allow-update any found in $cfg"
    elif egrep -q 'allow-update\s*\{' "$cfg"; then
        ok "allow-update access control configured in $cfg"
    else
        ok "allow-update not explicitly enabled in $cfg"
    fi
}

ubuntu2404() {
    _check_allow_update
}

run
