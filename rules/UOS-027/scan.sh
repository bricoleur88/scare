#!/bin/bash

source ../utils

TARGET_USER="${UOS_TARGET_USER:-${SUDO_USER:-root}}"
TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"

common() {
    file_should_not_exist /etc/hosts.equiv
    file_should_not_exist /root/.rhosts
    file_should_not_exist "$TARGET_HOME/.rhosts"
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
