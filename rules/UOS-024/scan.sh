#!/bin/bash

source ../utils

TARGET_USER="${UOS_TARGET_USER:-${SUDO_USER:-root}}"
TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"

common() {

    for DONT_USE_FILE in /root/.kshrc /root/.cshrc /root/.login "$TARGET_HOME/.kshrc" "$TARGET_HOME/.login" /tcb/file/auth /etc/snmp/snmpd.conf
    do
        file_should_not_exist "$DONT_USE_FILE"
    done

    file_should_be_owned_by /etc/profile root
    # 2026 modified to check 644 instead of 755
    file_should_be_mode /etc/profile 644
    #file_should_be_mode /etc/profile 755

    for ROOT_FILE in /root/.bashrc /root/.bash_history
    do
        file_should_be_owned_by "$ROOT_FILE" root
        file_should_be_mode "$ROOT_FILE" 600
    done

    for TARGET_FILE in "$TARGET_HOME/.bash_history" "$TARGET_HOME/.bash_logout" "$TARGET_HOME/.bashrc"
    do
        file_should_be_owned_by "$TARGET_FILE" "$TARGET_USER"
        file_should_be_mode "$TARGET_FILE" 644
    done

}


ubuntu2004() {
    common
    file_should_not_exist /etc/inittab

    file_should_be_owned_by /root/.profile root
    file_should_be_mode /root/.profile 600

    file_should_be_owned_by "$TARGET_HOME/.profile" "$TARGET_USER"
    file_should_be_mode "$TARGET_HOME/.profile" 644
}

ubuntu2404() {
    common
    
    file_should_not_exist /etc/inittab

    file_should_be_owned_by /root/.profile root
    file_should_be_mode /root/.profile 600

    file_should_be_owned_by "$TARGET_HOME/.profile" "$TARGET_USER"
    file_should_be_mode "$TARGET_HOME/.profile" 644
}

run
