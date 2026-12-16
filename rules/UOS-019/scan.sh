#!/bin/bash

source ../utils

# KISA 2026: 소유자 root, 권한 644 이하
common() {
    file_should_be_owned_by /etc/hosts root

    local mode
    mode=$(stat -c%a /etc/hosts 2>/dev/null)
    if [ -z "$mode" ]; then
        not_ok "cannot stat /etc/hosts"
    elif (( 8#$mode & ~8#644 )); then
        not_ok "/etc/hosts mode=$mode (less strict than 644)"
    else
        ok "/etc/hosts mode=$mode (644 or stricter)"
    fi
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
