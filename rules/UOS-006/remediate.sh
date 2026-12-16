#!/bin/bash

source ../utils

TARGET_USER="${UOS_TARGET_USER:-${SUDO_USER:-root}}"

# KISA 2026 U-06: su 명령어를 특정 그룹(wheel)에 속한 사용자만 사용하도록 제한
#   1) PAM: /etc/pam.d/su 에 "auth required pam_wheel.so" 활성화
#   2) 파일 권한: su 를 root:wheel 4750 으로 설정
#
# 이전 버전은 /etc/sudoers 에 "%wheel ALL=(ALL:ALL) ALL" 을 실행할 때마다 덧붙였다.
# sudo 권한 부여는 이 항목의 기준에 없으므로 더 이상 추가하지 않는다.
# (이미 추가된 줄은 그 줄로 sudo 를 쓰는 계정이 있을 수 있어 지우지 않는다)
_enable_pam_wheel() {
    local f=/etc/pam.d/su

    if grep -Eq '^[[:space:]]*auth[[:space:]]+required[[:space:]]+pam_wheel\.so' "$f"; then
        return 0
    fi

    # Ubuntu 기본 파일의 주석 처리된 줄을 활성화
    sed -i -E '0,/^#[[:space:]]*auth[[:space:]]+required[[:space:]]+pam_wheel\.so[[:space:]]*$/s//auth       required   pam_wheel.so/' "$f"

    # 주석 줄이 없던 경우: pam_rootok 바로 아래에 추가 (root 는 제한 없이 su 가능해야 함)
    if ! grep -Eq '^[[:space:]]*auth[[:space:]]+required[[:space:]]+pam_wheel\.so' "$f"; then
        sed -i -E '0,/^[[:space:]]*auth[[:space:]]+sufficient[[:space:]]+pam_rootok\.so.*/s//&\nauth       required   pam_wheel.so/' "$f"
    fi
}

ubuntu2004() {
    groupadd -f --system wheel

    _enable_pam_wheel

    # Ubuntu 24.04 는 /bin 이 /usr/bin 의 심볼릭 링크이므로 같은 파일이다
    chgrp wheel /usr/bin/su
    chmod 4750 /usr/bin/su

    if [ "$TARGET_USER" != "root" ]; then
        usermod -aG wheel "$TARGET_USER"
    fi

    if grep -Eq '^[[:space:]]*auth[[:space:]]+required[[:space:]]+pam_wheel\.so' /etc/pam.d/su; then
        ok "su restricted to wheel group (pam_wheel + root:wheel 4750)"
    else
        not_ok "pam_wheel.so is not enabled in /etc/pam.d/su"
    fi

    local dup
    dup=$(grep -c '^%wheel[[:space:]]' /etc/sudoers 2>/dev/null)
    if [ "${dup:-0}" -gt 1 ]; then
        manual "/etc/sudoers has $dup duplicate '%wheel' lines added by an earlier SCARE version. remove the extras with visudo if not needed"
    fi
}

ubuntu2404() {
    ubuntu2004
}

run
