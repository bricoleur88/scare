#!/bin/bash

source ../utils

_restrict_ftp_shell() {
    if ! id ftp >/dev/null 2>&1; then
        ok "ftp user does not exist. no remediation needed"
        return
    fi

    local target_shell
    if [ -x /usr/sbin/nologin ]; then
        target_shell=/usr/sbin/nologin
    elif [ -x /sbin/nologin ]; then
        target_shell=/sbin/nologin
    else
        target_shell=/bin/false
    fi

    usermod -s "$target_shell" ftp
    ok "ftp shell updated to $target_shell"
}


ubuntu2004() {
    _restrict_ftp_shell
}

ubuntu2404() {
    ubuntu2004
}

run
