#!/bin/bash

source ../utils

# SSH 서버가 없으면(Ubuntu Desktop 기본 설치 등) SSH 배너는 점검 대상이 아니다.
# 설치되어 있으면 파일 내용이 아니라 sshd 가 실제로 적용하는 값(sshd -T)으로 판정한다.
# (sshd_config.d/*.conf 에 설정한 경우도 인정)
_check_ssh_banner() {
    if ! command -v sshd >/dev/null 2>&1 || [ ! -f /etc/ssh/sshd_config ]; then
        ok "ssh server not installed (ssh banner not required)"
        return
    fi

    local value
    mkdir -p /run/sshd 2>/dev/null
    value=$(sshd -T 2>/dev/null | awk 'tolower($1)=="banner" {print $2; exit}')

    if [ -z "$value" ]; then
        file_should_contain /etc/ssh/sshd_config '^Banner /etc/issue.net'
    elif [ "$value" != "none" ] && [ -s "$value" ]; then
        ok "effective ssh Banner: $value"
    else
        not_ok "effective ssh Banner: $value (expected a banner file such as /etc/issue.net)"
    fi
}

common() {
    file_should_exist /etc/motd
    file_should_exist /etc/issue
    file_should_exist /etc/issue.net
    _check_ssh_banner

    package_should_not_be_installed telnetd

    # 사용 중일 수 있는 서비스는 설치 여부만으로 취약 판정하지 않는다.
    # 설치되어 있으면 서비스별 경고 메시지(배너) 설정 여부를 직접 확인한다.
    local pkg
    for pkg in bind9 ftpd vsftpd sendmail postfix; do
        if is_pkg_installed "$pkg"; then
            manual "$pkg is installed. set a login warning banner for it, or remove it if unused"
        else
            ok "$pkg not installed"
        fi
    done
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
