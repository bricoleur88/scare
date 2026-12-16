#!/bin/bash

source ../utils

HOLD_CONF="/etc/apt/apt.conf.d/51scare-unattended-blacklist"

_setup_unattended_upgrades() {
    apt update
    apt install -y unattended-upgrades

    cat > /etc/apt/apt.conf.d/20auto-upgrades <<EOC
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
EOC

    systemctl enable --now unattended-upgrades || true
    ok "configured unattended-upgrades policy"
}

# GPU 드라이버 / 컨테이너 런타임은 자동 업데이트에서 제외한다.
#   - NVIDIA 드라이버나 커널이 무인 업데이트되면 재부팅 전까지 nvidia-smi 가 동작하지 않거나
#     (Driver/library version mismatch), 새 커널용 모듈이 없어 재부팅 후 GPU 를 쓰지 못할 수 있다.
#   - docker-ce / containerd 가 업데이트되면 데몬이 재시작되어 컨테이너가 중단된다.
# 제외한 패키지는 점검 시간에 수동으로 업데이트해야 한다.
#   SCARE_UU_BLACKLIST=0 으로 이 설정을 끌 수 있다.
_setup_blacklist() {
    local entries=""

    if [ "${SCARE_UU_BLACKLIST:-1}" != "1" ]; then
        rm -f "$HOLD_CONF"
        warn "SCARE_UU_BLACKLIST=0. GPU driver / container runtime may be upgraded automatically"
        return
    fi

    if has_nvidia_driver; then
        entries="$entries nvidia- libnvidia- xserver-xorg-video-nvidia linux-image- linux-headers- linux-modules- linux-generic"
    fi
    if has_docker_engine; then
        entries="$entries docker-ce docker\\.io containerd nvidia-container-toolkit libnvidia-container"
    fi

    if [ -z "$entries" ]; then
        rm -f "$HOLD_CONF"
        return
    fi

    {
        echo "// Managed by SCARE (UOS-064). Packages excluded from unattended upgrades."
        echo "// Upgrade them manually in a maintenance window, then reboot if the kernel or GPU driver changed."
        echo "Unattended-Upgrade::Package-Blacklist {"
        local e
        for e in $entries; do
            echo "    \"$e\";"
        done
        echo "};"
    } > "$HOLD_CONF"
    chmod 644 "$HOLD_CONF"

    ok "excluded GPU driver / kernel / container runtime from unattended upgrades ($HOLD_CONF)"
    manual "excluded packages need manual patching. schedule: apt update && apt upgrade && reboot, then check nvidia-smi / docker"
}

ubuntu2004() {
    _setup_unattended_upgrades
    _setup_blacklist
}

ubuntu2404() {
    ubuntu2004
}

run
