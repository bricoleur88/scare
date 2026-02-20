#!/bin/bash

source ../utils

TARGET_USER="${UOS_TARGET_USER:-${SUDO_USER:-root}}"

ubuntu2004() {
    sed -i "N;s/# auth\(\s\+required\s\+pam_wheel.so\n\)/auth\1/" /etc/pam.d/su
    groupadd --system wheel
    chgrp wheel /bin/su
    chgrp wheel /usr/bin/su
    chmod 4750 /bin/su
    chmod 4750 /usr/bin/su
    if [ "$TARGET_USER" != "root" ]; then
        usermod -aG wheel "$TARGET_USER"
    fi
    echo -e "%wheel  ALL=(ALL:ALL) ALL" >> /etc/sudoers
}

ubuntu2404() {
    ubuntu2004
}

run
