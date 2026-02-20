#!/bin/bash

source ../utils

ubuntu2404() {
    apt purge -y telnetd inetutils-telnetd || true
    systemctl disable --now telnet.socket 2>/dev/null || true

    if [ -f /etc/inetd.conf ]; then
        sed -i '/^[^#].*telnet/s/^/#/' /etc/inetd.conf
    fi

    apt install -y openssh-server
    systemctl enable --now ssh || systemctl enable --now sshd
    ok "telnet disabled and ssh enabled"
}

run
