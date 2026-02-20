#!/bin/bash

source ../utils


ubuntu2004() {
    apt install -y libpam-pwquality
    ldconfig

    sed -i "s/# difok = ./difok = 0/" /etc/security/pwquality.conf
    sed -i "s/# minlen = ./minlen = 9/" /etc/security/pwquality.conf
    sed -i "s/# dcredit = ./dcredit = -1/" /etc/security/pwquality.conf
    sed -i "s/# ucredit = ./ucredit = -1/" /etc/security/pwquality.conf
    sed -i "s/# lcredit = ./lcredit = -1/" /etc/security/pwquality.conf
    sed -i "s/# ocredit = ./ocredit = -1/" /etc/security/pwquality.conf
}

ubuntu2404() {
    apt install -y libpam-pwquality
    #kisa 2026
    sed -i 's/^#\?minlen.*/minlen = 8/' /etc/security/pwquality.conf
    sed -i 's/^#\?dcredit.*/dcredit = -1/' /etc/security/pwquality.conf
    sed -i 's/^#\?ucredit.*/ucredit = -1/' /etc/security/pwquality.conf
    sed -i 's/^#\?lcredit.*/lcredit = -1/' /etc/security/pwquality.conf
    sed -i 's/^#\?ocredit.*/ocredit = -1/' /etc/security/pwquality.conf

    # enforce_for_root 추가 kisa2026 (없으면 추가) : root 계정에도 패스워드 품질 정책 적용
    grep -q '^enforce_for_root' /etc/security/pwquality.conf || echo "enforce_for_root" >> /etc/security/pwquality.conf

    # (MIN MAX) PASS_DAYS 설정 kisa2026 : 패스워드 최대/최소 사용 기간 설정
    set_login_defs_pass_policy 1 90
}

run
