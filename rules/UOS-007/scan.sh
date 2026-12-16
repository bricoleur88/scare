#!/bin/bash

source ../utils

# lp, uucp, nuucp 는 Ubuntu 기본 시스템 계정(base-passwd)이며 패키지(cups, hplip 등)의
# dpkg-statoverride 가 참조한다. 삭제하면 이후 apt/dpkg 작업이 실패하므로
# 삭제 대신 "로그인 불가 상태"를 양호로 판단한다.
_account_should_be_absent_or_locked() {
    local user="$1" shell

    if ! getent passwd "$user" >/dev/null 2>&1; then
        ok "$user account does not exist"
        return
    fi

    shell=$(getent passwd "$user" | cut -d: -f7)
    case "$shell" in
        /usr/sbin/nologin|/sbin/nologin|/bin/false|/usr/bin/false)
            ok "$user shell: $shell"
            ;;
        *)
            not_ok "$user shell: $shell (expected nologin)"
            ;;
    esac

    user_should_not_be_able_to_login "$user"
}

ubuntu2004() {
    _account_should_be_absent_or_locked lp
    _account_should_be_absent_or_locked uucp
    _account_should_be_absent_or_locked nuucp
}

ubuntu2404() {
    ubuntu2004
}

run
