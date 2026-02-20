#!/bin/bash

source ../utils

_check_inetd_files() {
    if [ -f /etc/inetd.conf ]; then
        file_should_be_owned_by /etc/inetd.conf root
        mode=$(stat -c%a /etc/inetd.conf)
        if [ "$mode" -le 600 ]; then
            ok "/etc/inetd.conf mode <= 600"
        else
            not_ok "/etc/inetd.conf mode is $mode (>600)"
        fi
    else
        ok "/etc/inetd.conf not found"
    fi

    if [ -f /etc/xinetd.conf ]; then
        file_should_be_owned_by /etc/xinetd.conf root
        mode=$(stat -c%a /etc/xinetd.conf)
        if [ "$mode" -le 600 ]; then
            ok "/etc/xinetd.conf mode <= 600"
        else
            not_ok "/etc/xinetd.conf mode is $mode (>600)"
        fi
    else
        ok "/etc/xinetd.conf not found"
    fi
}


ubuntu2004() {
    _check_inetd_files
}

ubuntu2404() {
    ubuntu2004
}

run
