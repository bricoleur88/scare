#!/bin/bash

source ../utils

DROPIN_DIR="/etc/ssh/sshd_config.d"
DROPIN_FILE="$DROPIN_DIR/00-scare.conf"

common() {

    sed -i 's/^#*PermitRootLogin\(\s\+\)[a-zA-Z]*/PermitRootLogin\1no/' /etc/ssh/sshd_config
    systemctl restart sshd
    
}


ubuntu2004() {
    common
    apt remove -y telnetd
}

# Ubuntu 24.04 의 기본값은 주석 처리된 "#PermitRootLogin prohibit-password" 이고,
# sshd_config.d/*.conf 가 본 파일보다 먼저 적용된다. (먼저 나온 값이 우선)
# 따라서 가장 먼저 읽히는 drop-in 파일에 값을 지정한다.
ubuntu2404() {
    if [ ! -f /etc/ssh/sshd_config ]; then
        ok "sshd_config not found (remote terminal service unused)"
        return
    fi

    if grep -Eq '^[[:space:]]*Include[[:space:]]+/etc/ssh/sshd_config\.d/\*\.conf' /etc/ssh/sshd_config; then
        mkdir -p "$DROPIN_DIR"
        # 기존 설정이 있으면 PermitRootLogin 줄만 교체하고 나머지는 유지
        if [ -f "$DROPIN_FILE" ]; then
            sed -i '/^[[:space:]]*PermitRootLogin[[:space:]]/Id' "$DROPIN_FILE"
        fi
        echo "PermitRootLogin no" >> "$DROPIN_FILE"
        chmod 644 "$DROPIN_FILE"
    else
        # Include 가 없는 구성: 본 파일을 직접 수정 (주석 처리된 기본값 포함)
        if grep -Eq '^[#[:space:]]*PermitRootLogin[[:space:]]' /etc/ssh/sshd_config; then
            sed -i -E '0,/^[#[:space:]]*PermitRootLogin[[:space:]].*/s//PermitRootLogin no/' /etc/ssh/sshd_config
        else
            echo "PermitRootLogin no" >> /etc/ssh/sshd_config
        fi
    fi

    mkdir -p /run/sshd 2>/dev/null
    if ! sshd -t; then
        not_ok "sshd config test failed. ssh was NOT restarted"
        return 1
    fi

    # 실행 중일 때만 재시작한다. (기존 SSH 세션은 유지됨)
    # socket activation 으로 대기 중이면 다음 접속 때 새 설정으로 시작된다.
    systemctl try-restart ssh.service 2>/dev/null || true

    local value
    value=$(sshd -T 2>/dev/null | awk 'tolower($1)=="permitrootlogin" {print tolower($2); exit}')
    if [ "$value" == "no" ]; then
        ok "effective PermitRootLogin: no"
    else
        not_ok "effective PermitRootLogin: ${value:-unknown} (another file may override it. check $DROPIN_DIR)"
    fi

    apt remove -y telnetd
}

run
