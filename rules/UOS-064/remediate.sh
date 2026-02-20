#!/bin/bash

source ../utils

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


ubuntu2004() {
    _setup_unattended_upgrades
}

ubuntu2404() {
    ubuntu2004
}

run
