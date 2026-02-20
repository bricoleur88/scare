#!/bin/bash

source ../utils


ubuntu2004() {
    sed -i "s/# silent/silent\ndeny = 5\nunlock_time = 600/" /etc/security/faillock.conf
}

ubuntu2404() {
    prepare_faillock 5 120
    ok "faillock.conf 설정 완료 (5회 실패 시 120초 잠금)"
}

run
