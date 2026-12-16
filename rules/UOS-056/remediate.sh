#!/bin/bash

source ../utils

FTP_USER_FILES="/etc/ftpusers /etc/ftpd/ftpusers /etc/vsftpd/ftpusers /etc/vsftpd/user_list /etc/vsftpd.ftpusers /etc/vsftpd.user_list"

_fix_permissions() {
    local f
    local found=0

    for f in $FTP_USER_FILES; do
        if [ -f "$f" ]; then
            found=1
            chown root:root "$f"
            chmod 640 "$f"
            ok "fixed ownership/permissions: $f"
        fi
    done

    if [ "$found" -eq 0 ]; then
        warn "no ftp user control file found. if ftp is enabled, create and manage ftpusers/user_list file"
    fi
}


# KISA 2026 판단 기준: 특정 IP주소/호스트에서만 FTP 접속 허용
# 허용 대역은 사이트마다 다르므로 현재 상태를 보여 주고 직접 설정하도록 안내한다.
_report_ip_access_control() {
    manual "restrict FTP clients by IP. e.g. 'ufw allow from <IP> to any port 21 proto tcp' (remove any 'allow 21' from Anywhere), or tcp_wrappers=YES in vsftpd.conf with 'vsftpd: <IP>' in /etc/hosts.allow"
    if command -v ufw >/dev/null 2>&1; then
        ufw status 2>/dev/null | grep -E '(^|[^0-9])21(/tcp)?[[:space:]]' || echo "ufw: no rule for port 21"
    fi
    grep -Ehs '^[[:space:]]*(vsftpd|proftpd|in\.ftpd)[[:space:]]*:' /etc/hosts.allow || echo "hosts.allow: no ftp entry"
}

ubuntu2004() {
    _fix_permissions
    if is_pkg_installed vsftpd || is_pkg_installed proftpd-basic || is_pkg_installed proftpd-core; then
        _report_ip_access_control
    fi
}

ubuntu2404() {
    ubuntu2004
}

run
