#!/bin/bash

source ../utils

LOGIN_NOT_REQUIRED_USER_LIST='daemon bin sys adm listen nobody nobody4 noaccess diag operator games gopher'

# KISA 2026 U-11 판단 기준: 로그인이 필요하지 않은 계정에 /bin/false(/sbin/nologin) 쉘 부여
_is_nologin_shell() {
    case "$1" in
        /usr/sbin/nologin|/sbin/nologin|/bin/false|/usr/bin/false) return 0 ;;
    esac
    return 1
}

common() {
    local user shell
    for user in $LOGIN_NOT_REQUIRED_USER_LIST
    do
        # if user not found, it's ok
        getent passwd "$user" >/dev/null 2>&1 || continue
        shell=$(getent passwd "$user" | cut -d: -f7)

        if _is_nologin_shell "$shell"; then
            ok "$user shell: $shell"
        else
            not_ok "$user shell: $shell"
        fi
    done
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
