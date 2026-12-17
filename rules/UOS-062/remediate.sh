#!/bin/bash

source ../utils

# SSH 서버가 설치된 경우에만 sshd 배너를 설정한다.
_set_ssh_banner() {
    local f=/etc/ssh/sshd_config
    if ! command -v sshd >/dev/null 2>&1 || [ ! -f "$f" ]; then
        ok "ssh server not installed (ssh banner skipped)"
        return 0
    fi

    if ! grep -Eq '^[[:space:]]*Banner[[:space:]]+/etc/issue\.net' "$f"; then
        if grep -Eq '^[#[:space:]]*Banner[[:space:]]' "$f"; then
            sed -i -E '0,/^[#[:space:]]*Banner[[:space:]].*/s//Banner \/etc\/issue.net/' "$f"
        else
            echo "Banner /etc/issue.net" >> "$f"
        fi
    fi

    mkdir -p /run/sshd 2>/dev/null
    if ! sshd -t; then
        not_ok "sshd config test failed. ssh was NOT restarted"
        return 1
    fi

    # 실행 중일 때만 재시작한다. (기존 SSH 세션은 유지됨)
    systemctl daemon-reload 2>/dev/null || true
    systemctl try-restart ssh.service 2>/dev/null || true
    ok "ssh Banner set to /etc/issue.net"
}

common() {
    cat > /etc/issue <<EOF

#############################################################
#                 Welcome to this ssh terminal              #
#         All connections are monitored and recorded        #
# Disconnect IMMEDIATELY if you are not an authorized user! #
#############################################################


EOF

    cat > /etc/issue.net <<EOF


#############################################################
#                 Welcome to this ssh terminal              #
#         All connections are monitored and recorded        #
# Disconnect IMMEDIATELY if you are not an authorized user! #
#############################################################



EOF

    cat > /etc/motd <<EOF


#############################################################
#                 Welcome to this ssh terminal              #
#         All connections are monitored and recorded        #
# Disconnect IMMEDIATELY if you are not an authorized user! #
#############################################################



EOF
}


ubuntu2004() {
    common
    _set_ssh_banner
}

ubuntu2404() {
    common
    _set_ssh_banner
}

run
