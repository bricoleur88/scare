#!/bin/bash

source ../utils

# DNS(bind9)를 사용하지 않는 장비는 양호(N/A)이므로 새로 설치하지 않는다.
# "apt upgrade <pkg>" 는 시스템 전체를 업그레이드하므로(커널, NVIDIA 드라이버 등 포함)
# 설치된 bind9 만 --only-upgrade 로 올린다.
_upgrade_bind9_only() {
    if ! is_pkg_installed bind9; then
        ok "bind9 not installed. no remediation needed (N/A)"
        return 0
    fi

    apt-get update || { not_ok "apt-get update failed"; return 1; }

    if DEBIAN_FRONTEND=noninteractive apt-get install -y --only-upgrade bind9; then
        ok "bind9 upgraded to the latest available version"
    else
        not_ok "bind9 upgrade failed"
        return 1
    fi

    warn "verify DNS security advisories after update"
}

ubuntu2004() {
    _upgrade_bind9_only
}

ubuntu2404() {
    ubuntu2004
}

run
