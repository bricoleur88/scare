#!/bin/bash

source ../utils

common() {
    file_should_exist /etc/motd
    file_should_exist /etc/issue
    file_should_exist /etc/issue.net
    file_should_contain /etc/ssh/sshd_config '^Banner /etc/issue.net'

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
