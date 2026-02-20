#!/bin/bash

source ../utils


ubuntu2004() {
    file_should_contain /etc/security/faillock.conf '^silent$'
    file_should_contain /etc/security/faillock.conf '^deny\s*=\s*5$'
    file_should_contain /etc/security/faillock.conf '^unlock_time\s*=\s*600$'
}

#KISA2026 - UOS-003: 계정 잠금 정책 설정 (Debian)
#pam.faillock 기반 동작으로 가이드에 대한 대체 정책 적용
ubuntu2404() {
    file_should_contain /etc/security/faillock.conf '^silent$'
    file_should_contain /etc/security/faillock.conf '^deny\s*=\s*5$'
    file_should_contain /etc/security/faillock.conf '^unlock_time\s*=\s*120$'
}

run
