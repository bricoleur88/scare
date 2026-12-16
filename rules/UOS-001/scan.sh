#!/bin/bash

source ../utils

# sshd_config.d/*.conf 가 본 파일보다 먼저 적용되므로(먼저 나온 값이 우선)
# 파일 내용이 아니라 sshd 가 실제로 적용하는 값(sshd -T)으로 판정한다.
_effective_permit_root_login() {
    mkdir -p /run/sshd 2>/dev/null
    sshd -T 2>/dev/null | awk 'tolower($1)=="permitrootlogin" {print tolower($2); exit}'
}

ubuntu2004() {
    file_should_not_contain /etc/ssh/sshd_config '^PermitRootLogin\s+yes'
}

ubuntu2404() {
    if ! command -v sshd >/dev/null 2>&1; then
        ok "sshd not installed (remote terminal service unused)"
        return
    fi

    local value
    value=$(_effective_permit_root_login)

    if [ -z "$value" ]; then
        warn "cannot read effective sshd config (sshd -T failed). falling back to file check"
        ubuntu2004
    elif [ "$value" == "no" ]; then
        ok "effective PermitRootLogin: no"
    else
        not_ok "effective PermitRootLogin: $value (expected: no)"
    fi
}

run
