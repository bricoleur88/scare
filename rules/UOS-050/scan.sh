#!/bin/bash

source ../utils

TITLE="DNS Zone Transfer 설정"
RISK="비인가자 Zone Transfer를 이용해 Zone 정보를 전송받아 호스트 정보, 시스 템 정보, 네트워크 구성 형태 등의 많은 정보를 파악할 수 있음"
OK_CONDITION="DNS 서비스 미사용 또는, Zone Transfer를 허가된 사용자에게만 허용한 경우"

_check_zone_transfer() {
    if [ ! -f /etc/bind/named.conf.options ] && [ ! -f /etc/named.conf ]; then
        ok "DNS service not configured"
        return
    fi

    cfg=/etc/bind/named.conf.options
    [ -f /etc/named.conf ] && cfg=/etc/named.conf

    if egrep -q 'allow-transfer[[:space:]]*\{[[:space:]]*any[[:space:]]*;[[:space:]]*\};' "$cfg"; then
        not_ok "allow-transfer any found in $cfg"
    elif egrep -q 'allow-transfer[[:space:]]*\{' "$cfg"; then
        ok "allow-transfer restriction configured in $cfg"
    else
        warn "allow-transfer directive not found in $cfg (verify default policy)"
    fi
}


ubuntu2004() {
    _check_zone_transfer
}

ubuntu2404() {
    ubuntu2004
}

run
