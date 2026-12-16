#!/bin/bash

source ../utils

LOGIN_NOT_REQUIRED_USER_LIST='daemon bin sys adm listen nobody nobody4 noaccess diag operator games gopher'

_is_nologin_shell() {
    case "$1" in
        /usr/sbin/nologin|/sbin/nologin|/bin/false|/usr/bin/false) return 0 ;;
    esac
    return 1
}

common() {
    local user shell changed=0
    for user in $LOGIN_NOT_REQUIRED_USER_LIST
    do
        # if user not found, it's ok
        getent passwd "$user" >/dev/null 2>&1 || continue
        shell=$(getent passwd "$user" | cut -d: -f7)

        if ! _is_nologin_shell "$shell"; then
            usermod -s /usr/sbin/nologin "$user" \
                && ok "$user shell: $shell -> /usr/sbin/nologin" \
                || not_ok "$user: failed to change shell ($shell)"
            changed=1
        fi
    done

    [ $changed -eq 0 ] && ok "all accounts that do not need login already have a nologin shell"
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
