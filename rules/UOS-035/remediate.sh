#!/bin/bash

source ../utils

_fix_vsftpd() {
    local cfg=""
    [ -f /etc/vsftpd/vsftpd.conf ] && cfg=/etc/vsftpd/vsftpd.conf
    [ -f /etc/vsftpd.conf ] && cfg=/etc/vsftpd.conf
    [ -z "$cfg" ] && return 0

    if grep -Eiq '^[[:space:]]*anonymous_enable[[:space:]]*=' "$cfg"; then
        sed -i -E 's/^[[:space:]]*anonymous_enable[[:space:]]*=.*/anonymous_enable=NO/I' "$cfg"
    else
        # 줄이 없으면 내장 기본값(YES)이 적용되므로 명시적으로 추가
        echo 'anonymous_enable=NO' >> "$cfg"
    fi
    systemctl try-restart vsftpd 2>/dev/null || true
    ok "vsftpd: anonymous_enable=NO ($cfg)"
}

_fix_samba() {
    local cfg=/etc/samba/smb.conf
    [ -f "$cfg" ] || return 0

    if grep -Eiq '^[[:space:]]*(guest ok|public)[[:space:]]*=[[:space:]]*(yes|true|1)' "$cfg"; then
        sed -i -E 's/^([[:space:]]*)(guest ok|public)([[:space:]]*=[[:space:]]*)(yes|true|1)[[:space:]]*$/\1\2\3no/I' "$cfg"
        systemctl try-restart smbd 2>/dev/null || true
        ok "samba: guest access disabled ($cfg)"
    fi
}

# 공유 범위와 계정 매핑은 서비스 용도에 따라 달라 자동으로 바꾸지 않는다
_report_manual() {
    local cfg
    for cfg in /etc/proftpd/proftpd.conf /etc/proftpd.conf; do
        if [ -f "$cfg" ] && grep -Eiq '^[[:space:]]*<Anonymous[[:space:]]' "$cfg"; then
            manual "proftpd: comment out the <Anonymous> ... </Anonymous> section in $cfg"
        fi
    done

    if [ -f /etc/exports ] && grep -Ev '^[[:space:]]*#' /etc/exports | grep -Eq 'anonuid|anongid'; then
        manual "nfs: remove anonuid/anongid options in /etc/exports, then run 'exportfs -ra'"
        grep -Ev '^[[:space:]]*#' /etc/exports | grep -E 'anonuid|anongid'
    fi
}

ubuntu2004() {
    _fix_vsftpd
    _fix_samba
    _report_manual
}

ubuntu2404() {
    ubuntu2004
}

run
