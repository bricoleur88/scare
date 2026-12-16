#!/bin/bash

source ../utils

# lp, uucp, nuucp 는 삭제하지 않고 로그인만 차단한다.
# (삭제 시 dpkg-statoverride 가 없는 계정을 참조하여 이후 패키지 설치가 실패함)
_lock_account() {
    local user="$1"

    if ! getent passwd "$user" >/dev/null 2>&1; then
        ok "$user account does not exist (skip)"
        return
    fi

    usermod -s /usr/sbin/nologin "$user"
    passwd -l "$user" >/dev/null
    ok "$user: shell set to nologin, password locked"
}

ubuntu2004() {
    _lock_account lp
    _lock_account uucp
    _lock_account nuucp
}

ubuntu2404() {
    ubuntu2004
}

run
