#!/bin/bash

source ../utils

# KISA 2026 U-45 판단 기준: 메일 서비스 버전이 최신 버전인 경우 양호
# (Sendmail, Postfix, Exim 대상. 사용하지 않으면 중지/비활성화)
# Ubuntu 에서는 설정된 저장소가 제공하는 최신 패키지인지로 판정한다.
_check_latest() {
    local pkg="$1" installed candidate

    if ! is_pkg_installed "$pkg"; then
        ok "$pkg not installed"
        return
    fi

    installed=$(dpkg-query -W -f='${Version}' "$pkg" 2>/dev/null)
    candidate=$(apt-cache policy "$pkg" 2>/dev/null | awk '/Candidate:/ {print $2}')

    if [ -z "$candidate" ] || [ "$candidate" == "(none)" ]; then
        warn "$pkg $installed is installed but no repository provides it. verify the version manually"
    elif [ "$installed" == "$candidate" ]; then
        ok "$pkg $installed is the latest version in the configured repositories"
    else
        not_ok "$pkg $installed is installed, $candidate is available"
    fi
}

common() {
    package_should_not_be_installed sendmail

    _check_latest postfix
    _check_latest exim4-daemon-light
    _check_latest exim4-daemon-heavy

    if is_pkg_installed postfix || is_pkg_installed exim4-daemon-light || is_pkg_installed exim4-daemon-heavy; then
        manual "mail service is installed. the result reflects the last 'apt update'. if the service is not used, stop and disable it"
    fi
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
