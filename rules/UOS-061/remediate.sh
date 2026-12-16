#!/bin/bash

source ../utils

# 출발지 제한이 없는 community 줄에 허용 주소를 지정한다.
#   SCARE_SNMP_ALLOW="10.0.0.5"  : 모니터링 서버 주소(또는 대역 10.0.0.0/24)
# 지정하지 않으면 자동으로 바꾸지 않는다. (임의로 127.0.0.1 로 제한하면
# 원격 모니터링이 끊기고, 고정 community 를 추가하면 추측 가능한 값이 된다)
ubuntu2404() {
    local cfg=/etc/snmp/snmpd.conf

    if [ ! -f "$cfg" ]; then
        ok "snmpd.conf not found (snmp unused)"
        return
    fi

    # IPv6 용 지시자(rocommunity6/rwcommunity6)는 IPv6 주소가 필요하므로 자동으로 바꾸지 않는다
    local open6
    open6=$(awk '$1 ~ /^(rocommunity6|rwcommunity6)$/ && (NF < 3 || $3 == "default" || $3 ~ /^-/) { $2 = "<community>"; print }' "$cfg")
    if [ -n "$open6" ]; then
        manual "IPv6 SNMP community without source restriction in $cfg. set an IPv6 source address or remove the line if IPv6 polling is unused"
        printf '%s\n' "$open6"
    fi

    local open
    open=$(awk '$1 ~ /^(rocommunity|rwcommunity)$/ && (NF < 3 || $3 == "default" || $3 ~ /^-/)' "$cfg")

    if [ -z "$open" ]; then
        ok "no unrestricted rocommunity/rwcommunity in $cfg"
        return
    fi

    if [ -z "${SCARE_SNMP_ALLOW:-}" ]; then
        manual "SNMP community without source restriction in $cfg. set the monitoring server address: 'rocommunity <community> <address>' or rerun with SCARE_SNMP_ALLOW=<address>"
        printf '%s\n' "$open" | awk '{ $2 = "<community>"; print }'
        return
    fi

    awk -v allow="$SCARE_SNMP_ALLOW" '
        $1 ~ /^(rocommunity|rwcommunity)$/ && NF == 2          { print $0 " " allow; next }
        $1 ~ /^(rocommunity|rwcommunity)$/ && $3 == "default"  { $3 = allow; print; next }
        $1 ~ /^(rocommunity|rwcommunity)$/ && $3 ~ /^-/        { $2 = $2 " " allow; print; next }
        { print }
    ' "$cfg" > "${cfg}.scare.tmp" && cat "${cfg}.scare.tmp" > "$cfg" && rm -f "${cfg}.scare.tmp"

    systemctl try-restart snmpd 2>/dev/null || true
    ok "restricted SNMP community source to $SCARE_SNMP_ALLOW"
}

run
