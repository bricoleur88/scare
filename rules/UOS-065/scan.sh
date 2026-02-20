#!/bin/bash

source ../utils

_check_chrony() {
    systemctl is-enabled chrony >/dev/null 2>&1 || systemctl is-enabled chronyd >/dev/null 2>&1
    if [ $? -eq 0 ]; then
        ok "chrony service enabled"
    else
        not_ok "chrony service not enabled"
    fi

    systemctl is-active chrony >/dev/null 2>&1 || systemctl is-active chronyd >/dev/null 2>&1
    if [ $? -eq 0 ]; then
        ok "chrony service active"
    else
        not_ok "chrony service not active"
    fi

    cfg="/etc/chrony/chrony.conf"
    [ -f /etc/chrony.conf ] && cfg=/etc/chrony.conf
    file_should_contain "$cfg" '^(server|pool)\s+'
}

ubuntu2404() {
    _check_chrony
}

run
