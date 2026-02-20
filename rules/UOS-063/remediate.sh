#!/bin/bash

source ../utils

ubuntu2004() {
    chown root:root /etc/sudoers
    chmod 640 /etc/sudoers
    visudo -c >/dev/null 2>&1
    if [ $? -eq 0 ]; then
        ok "sudoers ownership/permission fixed"
    else
        not_ok "sudoers syntax check failed"
    fi
}

ubuntu2404() {
    chown root:root /etc/sudoers
    chmod 440 /etc/sudoers   # Ubuntu 기본 권한은 440이므로 640에서 440으로 변경

    if visudo -c >/dev/null 2>&1; then
        ok "sudoers fixed to secure state"
    else
        not_ok "sudoers syntax check failed"
    fi
}

run
