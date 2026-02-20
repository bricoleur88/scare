#!/bin/bash

source ../utils

TARGET_USER="${UOS_TARGET_USER:-${SUDO_USER:-root}}"
TARGET_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"

common() {
    file_should_be_owned_by /etc/profile root
    file_should_be_mode /etc/profile 644

    for ROOT_FILE in /root/.bashrc /root/.bash_history
    do
        chown root:root "$ROOT_FILE"
        chmod 600 "$ROOT_FILE"
    done

    for TARGET_FILE in "$TARGET_HOME/.bash_history" "$TARGET_HOME/.bash_logout" "$TARGET_HOME/.bashrc"
    do
        chown "$TARGET_USER:$TARGET_USER" "$TARGET_FILE"
        chmod 600 "$TARGET_FILE"
    done
}


ubuntu2004() {
    common

    chown root:root /root/.profile
    chmod 600 /root/.profile

    chown "$TARGET_USER:$TARGET_USER" "$TARGET_HOME/.profile"
    chmod 600 "$TARGET_HOME/.profile"
}

# re-design for Ubuntu 24.04
ubuntu2404() {
    chown root:root /root/.profile
    sudo chmod 600 /root/.profile

    CURRENT_MODE=$(stat -c%a /etc/profile)

    if [ "$CURRENT_OWNER" != "root" ]; then
        chown root:root /etc/profile
        ok "fixed owner: /etc/profile -> root"
    else
        ok "owner ok: /etc/profile root"
    fi

    if [ "$CURRENT_MODE" -ne 644 ]; then
        chmod 644 /etc/profile
        ok "fixed mode: /etc/profile -> 644"
    else
        ok "mode ok: /etc/profile 644"
    fi

    for ROOT_FILE in "/root/.bashrc" "/root/.bash_history"
    do
        chown root:root "$ROOT_FILE"
        ok "fixed owner: $ROOT_FILE -> root"
        sudo chmod 600 "$ROOT_FILE"
        ok "fixed mode: $ROOT_FILE -> 600"
    done

    for TARGET_FILE in "$TARGET_HOME/.bash_history" "$TARGET_HOME/.bash_logout" "$TARGET_HOME/.bashrc"
    do
        chown "$TARGET_USER:$TARGET_USER" "$TARGET_FILE"
        ok "fixed owner: $TARGET_FILE -> $TARGET_USER"
        chmod 644 "$TARGET_FILE"
        ok "fixed mode: $TARGET_FILE -> 644"
    done
}

run
