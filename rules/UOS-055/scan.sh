#!/bin/bash

source ../utils

TITLE="ftp 계정 shell 제한"
RISK="불필요한 기본 계정에 쉘(Shell)을 부여할 경우, 공격자에게 해당 계정이 노 출되어 ftp 기본 계정으로 시스템 접근하여 공격이 가능해짐"
OK_CONDITION="ftp 계정에 /bin/false 또는 nologin 쉘이 부여되어 있는 경우"

_check_ftp_shell() {
    if ! id ftp >/dev/null 2>&1; then
        ok "ftp user does not exist"
        return
    fi

    local ftp_shell
    ftp_shell=$(getent passwd ftp | cut -d: -f7)

    if [ "$ftp_shell" = "/bin/false" ] || [ "$ftp_shell" = "/usr/sbin/nologin" ] || [ "$ftp_shell" = "/sbin/nologin" ]; then
        ok "ftp shell is restricted: $ftp_shell"
    else
        not_ok "ftp shell is not restricted: $ftp_shell"
    fi
}


ubuntu2004() {
    _check_ftp_shell
}

ubuntu2404() {
    ubuntu2004
}

run
