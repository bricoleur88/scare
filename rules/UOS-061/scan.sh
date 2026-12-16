#!/bin/bash

source ../utils

# 접근 제어가 없는 community 줄:
#   - 출발지(source)를 지정하지 않았거나 "default"(모든 호스트)로 지정한 rocommunity/rwcommunity
#   - 출발지가 "default" 인 com2sec
_unrestricted_lines() {
    awk '
        $1 ~ /^(rocommunity|rwcommunity|rocommunity6|rwcommunity6)$/ {
            if (NF < 3 || $3 == "default" || $3 ~ /^-/) print FILENAME ": " $1 " <community> " ($3 == "" ? "(no source)" : $3)
        }
        ($1 == "com2sec" || $1 == "com2sec6") && $(NF-1) == "default" {
            print FILENAME ": " $1 " " $2 " default <community>"
        }
    ' /etc/snmp/snmpd.conf /etc/snmp/snmpd.conf.d/*.conf 2>/dev/null
}

_check_snmp_access() {
    if [ ! -f /etc/snmp/snmpd.conf ]; then
        ok "snmpd.conf not found (snmp unused)"
        return
    fi

    local open
    open=$(_unrestricted_lines)

    if [ -n "$open" ]; then
        not_ok "SNMP community without source restriction:"
        printf '%s\n' "$open"
    else
        ok "snmp access control configured (no unrestricted community)"
    fi
}

ubuntu2404() {
    _check_snmp_access
}

run
