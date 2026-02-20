#!/bin/bash

source ../utils

common() {
    DUP_GID=$(cut -d: -f3 /etc/passwd | sort -n | uniq -d)
    if [ -z $DUP_GID ];then
        ok "No duplicated GID"
    else
        warn "Duplicated GID : $DUP_GID"
    fi
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
