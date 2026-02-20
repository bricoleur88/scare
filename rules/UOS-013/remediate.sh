#!/bin/bash

source ../utils

_set_login_defs() {
    if grep -q '^ENCRYPT_METHOD' /etc/login.defs; then
        sed -i 's/^ENCRYPT_METHOD.*/ENCRYPT_METHOD SHA512/' /etc/login.defs
    else
        echo 'ENCRYPT_METHOD SHA512' >> /etc/login.defs
    fi
}

#_set_common_password() {
#    if grep -q 'pam_unix.so' /etc/pam.d/common-password; then
#        if ! grep -q 'pam_unix.so.*sha512' /etc/pam.d/common-password; then
#            sed -i '/pam_unix\.so/ s/$/ sha512/' /etc/pam.d/common-password
#        fi
#    fi
#}

_set_common_password() {
    local f="/etc/pam.d/common-password"
    local line

    [ -f "$f" ] || { not_ok "$f not found"; return 1; }

    # 주석 제외 + password 스택 + pam_unix.so 라인(대표 1줄) 확인
    line=$(awk '
        $0 !~ /^[[:space:]]*#/ &&
        $1 == "password" &&
        $0 ~ /pam_unix\.so/
        {print; exit}
    ' "$f")

    if [ -z "$line" ]; then
        not_ok "no password pam_unix.so line in $f"
        return 1
    fi

    # yescrypt면 조치 없음
    if echo "$line" | grep -Eq '\byescrypt\b'; then
        ok "common-password uses yescrypt (no change)"
        return 0
    fi

    # sha512면 조치 없음
    if echo "$line" | grep -Eq '\bsha512\b'; then
        ok "common-password uses sha512 (no change)"
        return 0
    fi

    # 둘 다 없으면 sha512 추가 (주석 제외 + password pam_unix.so 라인만)
    cp -a "$f" "${f}.bak.$(date +%F_%H%M%S)" || return 1

    sed -i -E '
        /^[[:space:]]*#/b
        /^[[:space:]]*password[[:space:]].*pam_unix\.so/{
            s/[[:space:]]+$//
            s/$/ sha512/
        }
    ' "$f"

    ok "appended sha512 to pam_unix.so line(s) in $f"
}

ubuntu2404() {
    manual "existing user passwords should be reset to apply new hash policy"
    # 기본적으로는 이렇게 자동적용
    _set_login_defs
    _set_common_password
    
}

run
