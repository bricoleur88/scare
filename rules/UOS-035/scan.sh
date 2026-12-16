#!/bin/bash

source ../utils

# KISA 2026: FTP, NFS, Samba 의 익명 접근 제한
# 서비스가 설치되어 있지 않으면 양호(N/A)

_vsftpd_cfg() {
    [ -f /etc/vsftpd.conf ] && { echo /etc/vsftpd.conf; return; }
    [ -f /etc/vsftpd/vsftpd.conf ] && echo /etc/vsftpd/vsftpd.conf
}

_proftpd_cfg() {
    [ -f /etc/proftpd/proftpd.conf ] && { echo /etc/proftpd/proftpd.conf; return; }
    [ -f /etc/proftpd.conf ] && echo /etc/proftpd.conf
}

_check_ftp() {
    local cfg

    cfg=$(_vsftpd_cfg)
    if [ -n "$cfg" ]; then
        # vsftpd 의 내장 기본값은 anonymous_enable=YES 이므로, 명시적으로 NO 여야 한다
        if grep -Eiq '^[[:space:]]*anonymous_enable[[:space:]]*=[[:space:]]*NO' "$cfg"; then
            ok "vsftpd: anonymous_enable=NO ($cfg)"
        else
            not_ok "vsftpd: anonymous_enable is not set to NO ($cfg)"
        fi
    else
        ok "vsftpd not configured"
    fi

    cfg=$(_proftpd_cfg)
    if [ -n "$cfg" ]; then
        if grep -Eiq '^[[:space:]]*<Anonymous[[:space:]]' "$cfg"; then
            not_ok "proftpd: <Anonymous> section is enabled ($cfg)"
        else
            ok "proftpd: no active <Anonymous> section ($cfg)"
        fi
    else
        ok "proftpd not configured"
    fi
}

_check_nfs() {
    if [ ! -f /etc/exports ] || ! grep -Eq '^[[:space:]]*[^#[:space:]]' /etc/exports; then
        ok "nfs: no exported directory"
        return
    fi

    if grep -Ev '^[[:space:]]*#' /etc/exports | grep -Eq 'anonuid|anongid'; then
        not_ok "nfs: anonuid/anongid option found in /etc/exports"
    else
        ok "nfs: no anonymous mapping option in /etc/exports"
    fi
}

_check_samba() {
    local cfg=/etc/samba/smb.conf

    if [ ! -f "$cfg" ]; then
        ok "samba not configured"
        return
    fi

    if grep -Eiq '^[[:space:]]*(guest ok|public)[[:space:]]*=[[:space:]]*(yes|true|1)' "$cfg"; then
        not_ok "samba: guest access is enabled ($cfg)"
        grep -Ein '^[[:space:]]*(guest ok|public)[[:space:]]*=[[:space:]]*(yes|true|1)' "$cfg"
    else
        ok "samba: no share allows guest access ($cfg)"
    fi
}

ubuntu2004() {
    _check_ftp
    _check_nfs
    _check_samba
}

ubuntu2404() {
    ubuntu2004
}

run
