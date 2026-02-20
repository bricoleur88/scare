#!/bin/bash

source ../utils

_set_vsftpd_banner() {
    cfg=""
    [ -f /etc/vsftpd.conf ] && cfg=/etc/vsftpd.conf
    [ -f /etc/vsftpd/vsftpd.conf ] && cfg=/etc/vsftpd/vsftpd.conf

    if [ -n "$cfg" ]; then
        if grep -q '^ftpd_banner=' "$cfg"; then
            sed -i 's/^ftpd_banner=.*/ftpd_banner=Authorized access only/' "$cfg"
        else
            echo 'ftpd_banner=Authorized access only' >> "$cfg"
        fi
        systemctl restart vsftpd 2>/dev/null || true
    fi
}

_set_proftpd_banner() {
    cfg=""
    [ -f /etc/proftpd/proftpd.conf ] && cfg=/etc/proftpd/proftpd.conf
    [ -f /etc/proftpd.conf ] && cfg=/etc/proftpd.conf

    if [ -n "$cfg" ]; then
        if grep -q '^ServerIdent' "$cfg"; then
            sed -i 's/^ServerIdent.*/ServerIdent off/' "$cfg"
        else
            echo 'ServerIdent off' >> "$cfg"
        fi
        systemctl restart proftpd 2>/dev/null || true
    fi
}

ubuntu2404() {
    _set_vsftpd_banner
    _set_proftpd_banner
    ok "ftp banner information hardened"
}

run
