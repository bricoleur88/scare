#!/bin/bash

source ../utils

common() {
    NOUSER_FILE_LIST=$(sudo find / -path /sys -prune -o -path /run -prune -o -path /proc -prune -o -nouser -print)
    NOGROUP_FILE_LIST=$(sudo find / -path /sys -prune -o -path /run -prune -o -path /proc -prune -o -nogroup -print)

    if [ -z "${NOUSER_FILE_LIST}" ];then
        ok "no user file not found"
    else
        warn "no user file list"
        printf "${NOUSER_FILE_LIST}\n"
    fi

    if [ -z "${NOGROUP_FILE_LIST}" ];then
        ok "no group file not found"
    else
        warn "no group file list"
        printf "${NOGROUP_FILE_LIST}\n"
    fi
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
