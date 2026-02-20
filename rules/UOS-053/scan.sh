#!/bin/bash

source ../utils

_check_vsftpd_banner() {
    cfg=""
    [ -f /etc/vsftpd.conf ] && cfg=/etc/vsftpd.conf
    [ -f /etc/vsftpd/vsftpd.conf ] && cfg=/etc/vsftpd/vsftpd.conf

    if [ -n "$cfg" ]; then
        file_should_contain "$cfg" '^ftpd_banner=' || return
        file_should_not_contain "$cfg" 'ftpd_banner=.*(vsftpd|version|Ubuntu|Debian)'
    else
        ok "vsftpd config not found"
    fi
}

_check_proftpd_banner() {
    cfg=""
    [ -f /etc/proftpd/proftpd.conf ] && cfg=/etc/proftpd/proftpd.conf
    [ -f /etc/proftpd.conf ] && cfg=/etc/proftpd.conf

    if [ -n "$cfg" ]; then
        file_should_contain "$cfg" '^ServerIdent\s+off$|^ServerIdent\s+on\s+"[^"]+"$'
    else
        ok "proftpd config not found"
    fi
}

ubuntu2404() {
    _check_vsftpd_banner
    _check_proftpd_banner
}

run
