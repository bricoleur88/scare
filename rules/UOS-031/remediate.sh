#!/bin/bash

source ../utils

TARGET_USER="${UOS_TARGET_USER:-${SUDO_USER:-root}}"
TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"

common() {
    chmod 700 /root
    chmod 750 "$TARGET_HOME"
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
