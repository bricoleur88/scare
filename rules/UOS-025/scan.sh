#!/bin/bash

source ../utils

common() {
    WORLD_WRITABLE_FILE_LIST=$(find / -path /sys -prune -o -path /proc -prune -o -path /run -prune -o -type f -perm -2 -print)

    if [ -z "${WORLD_WRITABLE_FILE_LIST}" ];then
        ok "world writable file not found"
    else
        warn "world writable file list"
        printf "${WORLD_WRITABLE_FILE_LIST}\n"
    fi
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
