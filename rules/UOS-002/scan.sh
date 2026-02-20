#!/bin/bash

source ../utils

common() {
    # https://access.redhat.com/documentation/en-us/red_hat_enterprise_linux/7/html/security_guide/chap-hardening_your_system_with_tools_and_services

    file_should_contain /etc/security/pwquality.conf '^minlen\s*=\s*9'
    file_should_contain /etc/security/pwquality.conf '^lcredit\s*=\s*-1'
    file_should_contain /etc/security/pwquality.conf '^ucredit\s*=\s*-1'
    file_should_contain /etc/security/pwquality.conf '^dcredit\s*=\s*-1'
    file_should_contain /etc/security/pwquality.conf '^ocredit\s*=\s*-1'
}


ubuntu2004() {
    common
    file_should_contain /etc/security/pwquality.conf '^difok\s*=\s*0'
}

ubuntu2404() {
    manual "password quality 설정 출력"
    grep -E '^(minlen|dcredit|ucredit|lcredit|ocredit|enforce_for_root)' /etc/security/pwquality.conf
    manual "login.defs 패스워드 최대/최소 사용 기간 설정 출력"
    grep -E '^(PASS_MAX_DAYS|PASS_MIN_DAYS)' /etc/login.defs
    validate_pass_policy 1 90
}

run
