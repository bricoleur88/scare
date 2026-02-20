#!/bin/bash

source ../utils

TARGET_USER="${UOS_TARGET_USER:-${SUDO_USER:-root}}"
TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"

common() {
    rm -rf /etc/hosts.equiv /root/.rhosts "$TARGET_HOME/.rhosts"
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
