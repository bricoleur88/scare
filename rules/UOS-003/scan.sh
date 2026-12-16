#!/bin/bash

source ../utils


ubuntu2004() {
    file_should_contain /etc/security/faillock.conf '^silent$'
    file_should_contain /etc/security/faillock.conf '^deny\s*=\s*5$'
    file_should_contain /etc/security/faillock.conf '^unlock_time\s*=\s*600$'
}

# 잠금이 실제로 강제되려면 pam_faillock preauth 가 pam_unix 보다 먼저,
# authfail 이 pam_unix 뒤에 있어야 한다.
_check_pam_faillock_order() {
    local f=/etc/pam.d/common-auth pre unix fail

    pre=$(grep -nE '^[[:space:]]*auth[[:space:]].*pam_faillock\.so.*preauth' "$f" | head -1 | cut -d: -f1)
    unix=$(grep -nE '^[[:space:]]*auth[[:space:]].*pam_unix\.so' "$f" | head -1 | cut -d: -f1)
    fail=$(grep -nE '^[[:space:]]*auth[[:space:]].*pam_faillock\.so.*authfail' "$f" | head -1 | cut -d: -f1)

    if [ -z "$pre" ] || [ -z "$fail" ]; then
        not_ok "pam_faillock preauth/authfail not configured in $f"
    elif [ -z "$unix" ]; then
        warn "pam_unix.so not found in $f. verify the auth stack manually"
    elif [ "$pre" -lt "$unix" ] && [ "$unix" -lt "$fail" ]; then
        ok "pam_faillock order in $f: preauth -> pam_unix -> authfail"
    else
        not_ok "pam_faillock order in $f is wrong (lockout is not enforced). expected: preauth -> pam_unix -> authfail"
    fi
}

#KISA2026 - UOS-003: 계정 잠금 정책 설정 (Debian)
#pam.faillock 기반 동작으로 가이드에 대한 대체 정책 적용
ubuntu2404() {
    file_should_contain /etc/security/faillock.conf '^silent$'
    file_should_contain /etc/security/faillock.conf '^deny\s*=\s*5$'
    file_should_contain /etc/security/faillock.conf '^unlock_time\s*=\s*120$'
    _check_pam_faillock_order
}

run
