#!/bin/bash

source ../utils

ubuntu2004() {
    file_should_be_owned_by /etc/sudoers root
    file_should_be_mode /etc/sudoers 640

}

ubuntu2404() {
    file_should_be_owned_by /etc/sudoers root

    FILE="/etc/sudoers"
    MODE=$(stat -c%a "$FILE")

    OWNER=$((MODE / 100))
    GROUP=$(((MODE / 10) % 10))
    OTHER=$((MODE % 10))

    if [ "$OWNER" -le 6 ] && [ "$GROUP" -le 4 ] && [ "$OTHER" -eq 0 ]; then
        ok "sudoers mode secure ($MODE)"
    else
        not_ok "sudoers mode insecure ($MODE)"
    fi
}

run
