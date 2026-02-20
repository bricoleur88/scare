#!/bin/bash

source ../utils

TARGET_USER="${UOS_TARGET_USER:-${SUDO_USER:-root}}"
PROFILE_D_FILE="/etc/profile.d/${TARGET_USER}.sh"

common() {
    grep -q "^export UMASK=022" /etc/profile

    if [ $? -ne 0 ];then

        grep -q "^export UMASK=" /etc/profile

        if [ $? -eq 0 ];then
            sed -i 's/^export UMASK=.*/export UMASK=022/' /etc/profile
        else
            echo "export UMASK=022" >> /etc/profile
        fi
    fi

    grep -q "^umask 022$" /etc/profile

    if [ $? -ne 0 ];then
        grep -q "^umask .*" /etc/profile

        if [ $? -eq 0 ];then
            sed -i 's/^umask .*/umask 022/' /etc/profile
        else
            echo "umask 022" >> /etc/profile
        fi
    fi


    grep -q "^export UMASK=022" "$PROFILE_D_FILE" 2>/dev/null

    if [ $? -ne 0 ];then
        grep -q "^export UMASK=" "$PROFILE_D_FILE" 2>/dev/null

        if [ $? -eq 0 ];then
            sed -i 's/^export UMASK=.*/export UMASK=022/' "$PROFILE_D_FILE"
        else
            echo "export UMASK=022" >> "$PROFILE_D_FILE"
        fi
    fi


    grep -q "^umask 022$" "$PROFILE_D_FILE" 2>/dev/null

    if [ $? -ne 0 ];then
        grep -q "^umask .*" "$PROFILE_D_FILE" 2>/dev/null

        if [ $? -eq 0 ];then
            sed -i 's/^umask .*/umask 022/' "$PROFILE_D_FILE"
        else
            echo "umask 022" >> "$PROFILE_D_FILE"
        fi
    fi

}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
