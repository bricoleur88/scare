#!/bin/bash

source ../utils

TARGET_USER="${UOS_TARGET_USER:-${SUDO_USER:-root}}"
TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"

ENV_FILES=".profile .bashrc .bash_profile .bash_login .bash_logout .bash_history .kshrc .cshrc .login .exrc .netrc"

# 그룹/기타 쓰기 권한만 제거하고, 소유자가 root 도 해당 계정도 아닐 때만 소유자를 바꾼다.
# 권한 비트를 더하지 않는다. (이전 버전은 600 인 .bash_history 등을 644 로 바꿔
# 다른 사용자가 읽을 수 있게 만들었다)
_fix_env_file() {
    local file="$1" account="$2" owner mode

    [ -e "$file" ] || return 0

    owner=$(stat -c%U "$file")
    if [ "$owner" != "root" ] && [ "$owner" != "$account" ]; then
        chown "$account" "$file" && ok "fixed owner: $file $owner -> $account"
    fi

    mode=$(stat -c%a "$file")
    if (( 8#$mode & 8#022 )); then
        chmod go-w "$file" && ok "fixed mode: $file $mode -> $(stat -c%a "$file")"
    fi
}

common() {
    _fix_env_file /etc/profile root

    local f
    for f in $ENV_FILES; do
        _fix_env_file "/root/$f" root
    done

    if [ "$TARGET_USER" != "root" ]; then
        for f in $ENV_FILES; do
            _fix_env_file "$TARGET_HOME/$f" "$TARGET_USER"
        done
    fi

    ok "environment files checked (group/other write permission removed where present)"
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
