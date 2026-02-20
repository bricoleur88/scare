#!/bin/bash

source ../utils

common() {
    STATUS=$(systemctl show nfs-server | grep -w ActiveState | cut -d= -f2)
    if [ "$STATUS" == "active" ];then
        manual "NFS is running"
    fi
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
