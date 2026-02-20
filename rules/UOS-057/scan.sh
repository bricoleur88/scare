#!/bin/bash

source ../utils

TITLE="ftpusers 파일 설정(root 계정 접근제한)"
RISK="FTP 서비스는 아이디 및 패스워드가 암호화되지 않은 채로 전송되어 스니핑 에 의해서 관리자 계정의 아이디 및 패스워드가 노출될 수 있음"
OK_CONDITION="FTP 서비스가 비활성화 되어 있거나, 활성화 시 root 계정 접속을 차단 한 경우"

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

_check_root_restriction() {
    local found=0
    local protected=0
    local f

    for f in $FTP_USER_FILES; do
        if [ -f "$f" ]; then
            found=1
            if egrep -q '^root([[:space:]]|$)' "$f"; then
                protected=1
                ok "root is denied in $f"
            else
                not_ok "root deny entry not found in $f"
            fi
        fi
    done

    if [ "$found" -eq 0 ]; then
        not_ok "ftp user control file not found while ftp service is enabled"
        return
    fi

    if [ "$protected" -eq 0 ]; then
        not_ok "root is not denied in any ftp control file"
    fi
}


ubuntu2004() {
    if _is_ftp_enabled; then
        _check_root_restriction
    else
        ok "ftp service is disabled"
    fi
}

ubuntu2404() {
    ubuntu2004
}

run
