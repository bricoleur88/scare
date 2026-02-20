#!/bin/bash

source ../utils

_disable_ftp_service() {
    local svc
    for svc in vsftpd proftpd; do
        if systemctl list-unit-files --type=service | awk '{print $1}' | grep -q "^${svc}\\.service$"; then
            systemctl disable --now "$svc"
        fi
    done
}


ubuntu2004() {
    _disable_ftp_service
    apt purge -y vsftpd proftpd proftpd-basic pure-ftpd
    apt autoremove -y
}

ubuntu2404() {
    ubuntu2004
}

run
