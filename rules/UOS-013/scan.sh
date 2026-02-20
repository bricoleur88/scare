#!/bin/bash

source ../utils

_check_shadow_hash_algo() {
    weak=$(awk -F: '$2 ~ /^\$1\$/ || $2 ~ /^\$2/ {print $1}' /etc/shadow)
    if [ -n "$weak" ]; then
        not_ok "weak password hash users: $weak"
    else
        ok "no weak hash algorithm(41/42x) in /etc/shadow"
    fi
}

_check_common_password_hash_algo() {
    local f="/etc/pam.d/common-password"

    # pam_unix.so 설정 라인만(주석 제외) 추출
    local lines
    lines=$(awk '
        $0 !~ /^[[:space:]]*#/ && $0 ~ /pam_unix\.so/ {print}
    ' "$f")

    if [ -z "$lines" ]; then
        not_ok "no pam_unix.so line found in $f"
        return 1
    fi

    # 약한(또는 정책상 불허) 옵션 탐지: md5/descrypt/bigcrypt(nullok는 알고리즘은 아니지만 정책상 같이 막는 경우가 많음)
    # 필요 없으면 nullok는 빼세요.
    local weak
    weak=$(echo "$lines" | grep -E '\b(md5|descrypt|bigcrypt)\b')

    if [ -n "$weak" ]; then
        not_ok "weak hash option found in $f: $(echo "$weak" | tr '\n' ' | ')"
        return 1
    fi

    # 강한 알고리즘(yescrypt or sha512) 존재 여부 확인
    if echo "$lines" | grep -Eq '\b(yescrypt|sha512)\b'; then
        ok "pam_unix uses strong hash (yescrypt/sha512) in $f"
        return 0
    fi

    not_ok "pam_unix has no yescrypt/sha512 option in $f: $(echo "$lines" | tr '\n' ' | ')"
    return 1
}

ubuntu2404() {
    file_should_contain /etc/login.defs '^ENCRYPT_METHOD\s+SHA512$'
    #file_should_contain /etc/pam.d/common-password 'pam_unix\.so.*sha512'
    _check_shadow_hash_algo
    _check_common_password_hash_algo
}

run
