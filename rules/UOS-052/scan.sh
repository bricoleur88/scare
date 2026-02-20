#!/bin/bash

source ../utils

_check_telnet_service() {
    package_should_not_be_installed telnetd
    package_should_not_be_installed inetutils-telnetd
    process_should_not_be_running in.telnetd
    process_should_not_be_running telnetd

    systemctl is-enabled telnet.socket >/dev/null 2>&1
    if [ $? -eq 0 ]; then
        not_ok "telnet.socket enabled"
    else
        ok "telnet.socket not enabled"
    fi

    file_should_not_contain /etc/inetd.conf '^[^#].*telnet'
}

ubuntu2404() {
    _check_telnet_service
}

run
