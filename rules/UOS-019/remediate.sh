#!/bin/bash

source ../utils

# KISA 2026: 소유자 root, 권한 644 이하
# 600 으로 설정하면 root 가 아닌 프로세스가 /etc/hosts 를 읽지 못해 호스트명 해석이 실패한다.
common() {
    chown root:root /etc/hosts
    chmod 644 /etc/hosts
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
