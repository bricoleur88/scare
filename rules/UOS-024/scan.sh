#!/bin/bash

source ../utils

TARGET_USER="${UOS_TARGET_USER:-${SUDO_USER:-root}}"
TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"

ENV_FILES=".profile .bashrc .bash_profile .bash_login .bash_logout .bash_history .kshrc .cshrc .login .exrc .netrc"

# KISA 2026 U-24 판단 기준:
#   환경변수 파일의 소유자가 root 또는 해당 계정이고, root 와 소유자만 쓰기 권한을 가진 경우 양호
# 정확한 권한 값(644, 600)이 아니라 "그룹/기타 쓰기 권한이 없는지"로 판정한다.
_check_env_file() {
    local file="$1" account="$2" owner mode

    [ -e "$file" ] || return 0

    owner=$(stat -c%U "$file" 2>/dev/null)
    mode=$(stat -c%a "$file" 2>/dev/null)

    if [ "$owner" != "root" ] && [ "$owner" != "$account" ]; then
        not_ok "$file owner=$owner (expected root or $account)"
    elif (( 8#$mode & 8#022 )); then
        not_ok "$file mode=$mode (writable by group/others)"
    else
        ok "$file owner=$owner mode=$mode"
    fi
}

common() {

    for DONT_USE_FILE in /root/.kshrc /root/.cshrc /root/.login "$TARGET_HOME/.kshrc" "$TARGET_HOME/.login" /tcb/file/auth /etc/snmp/snmpd.conf
    do
        file_should_not_exist "$DONT_USE_FILE"
    done

    _check_env_file /etc/profile root

    local f
    for f in $ENV_FILES; do
        _check_env_file "/root/$f" root
    done

    if [ "$TARGET_USER" != "root" ]; then
        for f in $ENV_FILES; do
            _check_env_file "$TARGET_HOME/$f" "$TARGET_USER"
        done
    fi
}


ubuntu2004() {
    common
    file_should_not_exist /etc/inittab
}

ubuntu2404() {
    ubuntu2004
}

run
