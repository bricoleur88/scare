#!/bin/bash

source ../utils

TARGET_USER="${UOS_TARGET_USER:-${SUDO_USER:-root}}"
TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"

common() {
    file_should_be_owned_by /root root
    file_should_be_mode /root 700

    file_should_be_owned_by "$TARGET_HOME" "$TARGET_USER"
    file_should_be_mode "$TARGET_HOME" 750
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
