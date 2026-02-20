#!/bin/bash

source ../utils

TITLE="DNS 보안 버전 패치"
RISK="최신버전(2016.01 기준 9.10.3-P2) 이하의 버전에서는 서비스거부 공격, 버퍼 오버플로우(Buffer Overflow) 및 DNS 서버 원격 침입 등의 취약성이 존재함"
OK_CONDITION="DNS 서비스를 사용하지 않거나 주기적으로 패치를 관리하고 있는 경우"

_check_dns_patch_state() {
    if ! command -v named >/dev/null 2>&1 && ! dpkg --get-selections bind9 2>/dev/null | grep -q -w install && ! rpm -q bind >/dev/null 2>&1; then
        ok "DNS service not installed"
        return
    fi

    warn "DNS service installed. verify vendor security updates are applied"
    named -v 2>/dev/null || true
}


ubuntu2004() {
    _check_dns_patch_state
}

ubuntu2404() {
    ubuntu2004
}

run
