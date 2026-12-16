#!/bin/bash

source ../utils

BACKUP_DIR="/var/backups/scare"

_backup_once() {
    local f="$1"
    [ -f "$f" ] || return 0
    mkdir -p "$BACKUP_DIR"
    cp -a "$f" "$BACKUP_DIR/$(basename "$f").$(date +%F_%H%M%S)"
}

# 기존 내용을 덮어쓰지 않고 필요한 줄만 추가한다.
# 접속이 끊기지 않도록 hosts.allow 를 먼저, hosts.deny 를 나중에 설정한다.
common() {
    _backup_once /etc/hosts.allow
    _backup_once /etc/hosts.deny

    touch /etc/hosts.allow /etc/hosts.deny

    if ! grep -Eq '^sshd:' /etc/hosts.allow; then
        echo "sshd: ALL" >> /etc/hosts.allow
    fi

    if ! grep -Eq '^ALL:[[:space:]]*ALL' /etc/hosts.deny; then
        echo "ALL: ALL" >> /etc/hosts.deny
    fi
}

# Docker 가 설치된 장비에서 ufw 를 켜면 컨테이너 -> 호스트 통신이 기본 정책(deny incoming)에 막힌다.
# Docker bridge 네트워크 대역에서 호스트로 들어오는 트래픽을 허용한다.
# 허용하지 않으려면 SCARE_UFW_DOCKER=0 으로 실행한다.
_allow_docker_bridges() {
    command -v docker >/dev/null 2>&1 || return 0
    docker info >/dev/null 2>&1 || return 0

    if [ "${SCARE_UFW_DOCKER:-1}" != "1" ]; then
        warn "docker detected but SCARE_UFW_DOCKER=0. container -> host traffic may be blocked by ufw"
        return 0
    fi

    local net subnet
    for net in $(docker network ls --filter driver=bridge -q); do
        for subnet in $(docker network inspect -f '{{range .IPAM.Config}}{{.Subnet}} {{end}}' "$net" 2>/dev/null); do
            ufw allow from "$subnet" comment 'scare: docker bridge' >/dev/null \
                && ok "ufw: allowed docker bridge subnet $subnet (container -> host)"
        done
    done

    manual "ports published by docker (-p) are NOT filtered by ufw. bind internal ports to 127.0.0.1 or filter them in the DOCKER-USER chain"
    docker ps --format '{{.Names}}\t{{.Ports}}' | grep -E '0\.0\.0\.0:|\[::\]:' || true
}

_enable_ufw() {
    # --force : SSH 접속 중에도 확인 프롬프트 없이 활성화한다. (ssh 허용 규칙을 먼저 추가)
    ufw --force enable
}


ubuntu2004() {
    common

    ufw allow ssh
    ufw allow 80/tcp
    ufw allow 81/tcp
    ufw allow 8000/tcp
    ufw allow 9000/tcp
    ufw allow 8201/tcp
    ufw allow 8202/tcp
    ufw allow 8203/tcp
    ufw allow 9201/tcp
    ufw allow 1947/udp
    ufw allow 1947/tcp
    ufw allow 1948/tcp
    ufw allow 13824/tcp
    ufw allow 13825/tcp
    _enable_ufw
}

ubuntu2404() {
    common

    ufw allow ssh
    ufw allow 80/tcp
    ufw allow 81/tcp
    # please check the port number you want to open
    # ufw allow 8000/tcp
    _allow_docker_bridges
    _enable_ufw

}

run
