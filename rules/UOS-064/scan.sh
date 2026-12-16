#!/bin/bash

source ../utils

TITLE="최신 보안패치 및 벤더 권고사항 적용"
RISK="최신 보안패치가 적용되지 않을 경우, 이미 알려진 취약점을 통하여 공격자 에 의해 시스템 침해사고 발생 가능성이 존재함"
OK_CONDITION="패치 적용 정책을 수립하여 주기적으로 패치관리를 하고 있으며, 패치 관련 내용을 확인하고 적용했을 경우"

_check_ubuntu_patch_policy() {
    package_should_be_installed unattended-upgrades

    if [ -f /etc/apt/apt.conf.d/20auto-upgrades ]; then
        file_should_contain /etc/apt/apt.conf.d/20auto-upgrades 'APT::Periodic::Update-Package-Lists "1";'
        file_should_contain /etc/apt/apt.conf.d/20auto-upgrades 'APT::Periodic::Unattended-Upgrade "1";'
    else
        not_ok "/etc/apt/apt.conf.d/20auto-upgrades"
    fi

    systemctl is-enabled unattended-upgrades >/dev/null 2>&1
    if [ $? -eq 0 ]; then
        ok "unattended-upgrades service enabled"
    else
        warn "unattended-upgrades service is not enabled"
    fi

    # GPU/컨테이너 장비: 자동 업데이트 제외 설정 여부
    if has_nvidia_driver || has_docker_engine; then
        if apt-config dump 2>/dev/null | grep -q '^Unattended-Upgrade::Package-Blacklist:: "\(nvidia-\|docker\)'; then
            ok "GPU driver / container runtime are excluded from unattended upgrades"
            manual "excluded packages (kernel, GPU driver, docker) must be patched manually in a maintenance window"
        else
            warn "GPU driver / container runtime may be upgraded automatically (no Package-Blacklist). see UOS-064 remediate"
        fi
    fi

    warn "run apt update && apt upgrade regularly per policy"
}


ubuntu2004() {
    _check_ubuntu_patch_policy
}

ubuntu2404() {
    ubuntu2004
}

run
