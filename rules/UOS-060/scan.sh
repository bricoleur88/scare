#!/bin/bash

source ../utils

TITLE="SNMP Community String 복잡성 설정"

# 사용 중인(주석이 아닌) community string 목록: "<지시자> <문자열>"
_active_communities() {
    awk '
        $1 ~ /^(rocommunity|rwcommunity|rocommunity6|rwcommunity6)$/ { print $1, $2 }
        $1 == "com2sec" || $1 == "com2sec6" { print $1, $NF }
    ' /etc/snmp/snmpd.conf /etc/snmp/snmpd.conf.d/*.conf 2>/dev/null
}

# KISA 2026: public/private 금지,
#            영문자+숫자 10자리 이상 또는 영문자+숫자+특수문자 8자리 이상
_is_complex() {
    local s="$1"
    case "$s" in public|private) return 1 ;; esac
    [[ "$s" =~ [A-Za-z] ]] || return 1
    [[ "$s" =~ [0-9] ]] || return 1
    if [[ "$s" =~ [^A-Za-z0-9] ]]; then
        [ "${#s}" -ge 8 ]
    else
        [ "${#s}" -ge 10 ]
    fi
}

_check_snmp_community() {
    if [ ! -f /etc/snmp/snmpd.conf ]; then
        ok "snmpd.conf not found (snmp service likely unused)"
        return
    fi

    local list directive community bad=0
    list=$(_active_communities)

    if [ -z "$list" ]; then
        ok "no SNMP v1/v2c community string in use (SNMPv3 only or disabled)"
        return
    fi

    while read -r directive community; do
        if _is_complex "$community"; then
            ok "$directive community string meets the complexity rule"
        else
            # 문자열 자체는 출력하지 않는다
            not_ok "$directive community string is default(public/private) or too simple (length ${#community})"
            bad=1
        fi
    done <<< "$list"
}

ubuntu2004() {
    _check_snmp_community
}

ubuntu2404() {
    ubuntu2004
}

run
