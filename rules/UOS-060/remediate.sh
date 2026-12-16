#!/bin/bash

source ../utils

# 기본 community string(public/private)을 사용하는 줄을 비활성화한다.
# 새 community string 은 장비마다 달라야 하고 모니터링 시스템과 맞춰야 하므로
# 스크립트가 임의의 값을 넣지 않는다. (공개된 저장소의 고정 문자열은 추측 가능)
_harden_snmp_community() {
    local cfg=/etc/snmp/snmpd.conf

    if [ ! -f "$cfg" ]; then
        ok "snmpd.conf not found (snmp unused)"
        return
    fi

    if grep -Eq '^[[:space:]]*(ro|rw)community6?[[:space:]]+(public|private)([[:space:]]|$)' "$cfg"; then
        sed -i -E 's/^([[:space:]]*(ro|rw)community6?[[:space:]]+(public|private)([[:space:]]|$))/# \1/' "$cfg"
        ok "disabled default community string(public/private) lines in $cfg"
        systemctl try-restart snmpd 2>/dev/null || true
    else
        ok "no default community string(public/private) in $cfg"
    fi

    chown root:root "$cfg"
    chmod 640 "$cfg"

    if grep -Eq '^[[:space:]]*((ro|rw)community6?|com2sec6?)[[:space:]]' "$cfg"; then
        manual "SNMP v1/v2c community is in use. use 10+ chars (letters+digits) or 8+ chars (letters+digits+symbols), or switch to SNMPv3 (rouser/createUser)"
    fi
}

ubuntu2004() {
    _harden_snmp_community
}

ubuntu2404() {
    ubuntu2004
}

run
