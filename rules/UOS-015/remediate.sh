#!/bin/bash

source ../utils

common() {
    NOUSER_FILE_LIST=$(sudo find / -path /sys -prune -o -path /run -prune -o -path /proc -prune -o -nouser -print)
    NOGROUP_FILE_LIST=$(sudo find / -path /sys -prune -o -path /run -prune -o -path /proc -prune -o -nogroup -print)

    if [ -n "${NOUSER_FILE_LIST}" ];then
        manual "no user file list"
        printf "${NOUSER_FILE_LIST}\n"
    fi

    if [ -n "${NOGROUP_FILE_LIST}" ];then
        manual "no group file list"
        printf "${NOGROUP_FILE_LIST}\n"
    fi
}


ubuntu2004() {
    common

    # cups : network printer service
    # 해당 서비스가 /var/cache/cups 폴더 하위에 파일을 생성함
    # 파일의 GID,UID 값이 invalid 함
    apt remove cups cups-bsd cups-client cups-common --auto-remove
    rm -rf /var/cache/cups
    rm -rf var/cache/cups/ppds.dat

    # fwupd : auto firmware update service
    # 자동 업데이트는 지양
    # 해당 서비스가 /var/cache/private/fwupdmgr 폴더 하위에 파일을 생성함
    # 파일의 GID,UID 값이 invalid 함
    systemctl disable --now fwupd.service
    systemctl disable --now fwupd-refresh.timer
    rm -rf /var/cache/private/fwupdmgr
}

ubuntu2404() {
    ubuntu2004
}

run
