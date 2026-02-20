#!/bin/bash

source ../utils

ubuntu2404() {
    apt update
    apt install -y chrony

    cfg="/etc/chrony/chrony.conf"
    [ -f /etc/chrony.conf ] && cfg=/etc/chrony.conf

    if ! egrep -q '^(server|pool)\s+' "$cfg"; then
        echo 'pool 2.ubuntu.pool.ntp.org iburst' >> "$cfg"
    fi

    systemctl enable --now chrony 2>/dev/null || systemctl enable --now chronyd 2>/dev/null || true
    ok "chrony configured and enabled"
}

run
