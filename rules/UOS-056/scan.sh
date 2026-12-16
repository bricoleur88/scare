#!/bin/bash

source ../utils

TITLE="ftpusers 파일 소유자 및 권한 설정"
RISK="ftpusers 파일에 인가되지 않은 사용자를 등록하여 해당 계정을 이용, 불법 적인 FTP 서비스에 접근이 가능함"
OK_CONDITION="ftpusers 파일의 소유자가 root이고, 권한이 640 이하인 경우"

FTP_USER_FILES="/etc/ftpusers /etc/ftpd/ftpusers /etc/vsftpd/ftpusers /etc/vsftpd/user_list /etc/vsftpd.ftpusers /etc/vsftpd.user_list"

_is_ftp_enabled() {
    pidof vsftpd >/dev/null 2>&1 && return 0
    pidof proftpd >/dev/null 2>&1 && return 0
    dpkg --get-selections vsftpd 2>/dev/null | grep -q -w install && return 0
    dpkg --get-selections proftpd-basic 2>/dev/null | grep -q -w install && return 0
    rpm -q vsftpd >/dev/null 2>&1 && return 0
    rpm -q proftpd >/dev/null 2>&1 && return 0
    return 1
}

_check_permissions() {
    local found=0
    local f mode owner

    for f in $FTP_USER_FILES; do
        if [ -f "$f" ]; then
            found=1
            owner=$(stat -c%U "$f")
            mode=$(stat -c%a "$f")

            if [ "$owner" != "root" ]; then
                not_ok "$f owner is $owner (expected root)"
            else
                ok "$f owner is root"
            fi

            if [ "$mode" -le 640 ]; then
                ok "$f mode is $mode (<=640)"
            else
                not_ok "$f mode is $mode (>640)"
            fi
        fi
    done

    if [ "$found" -eq 0 ]; then
        not_ok "ftp user control file not found while ftp service is enabled"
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
    if _is_ftp_enabled; then
        _check_permissions
        _report_ip_access_control
    else
        ok "ftp service is disabled"
    fi
}

ubuntu2404() {
    ubuntu2004
}

run
