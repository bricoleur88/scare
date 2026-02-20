#!/bin/bash

source ../utils

TARGET_USER="${UOS_TARGET_USER:-${SUDO_USER:-root}}"
PROFILE_D_FILE="/etc/profile.d/${TARGET_USER}.sh"

common() {
    SESSION_TIME_OUT=300
    CONFIG_FILE=/etc/profile
    grep -q "^export TMOUT=$SESSION_TIME_OUT$" $CONFIG_FILE

    if [ $? -ne 0 ];then
        grep -q "^export TMOUT=" $CONFIG_FILE

        if [ $? -eq 0 ];then
            sed -i "s/^export TMOUT=.*/export TMOUT=$SESSION_TIME_OUT/" $CONFIG_FILE
        else
            echo "export TMOUT=$SESSION_TIME_OUT" >> $CONFIG_FILE
        fi
    fi

    CONFIG_FILE="$PROFILE_D_FILE"

    # profile.d target file may not exist
    grep -q "^export TMOUT=$SESSION_TIME_OUT$" $CONFIG_FILE 2>/dev/null

    if [ $? -ne 0 ];then
        if [ -f "$CONFIG_FILE" ];then
            sed -i "s/^export TMOUT=.*/export TMOUT=$SESSION_TIME_OUT/" $CONFIG_FILE
        else
            echo "export TMOUT=$SESSION_TIME_OUT" >> $CONFIG_FILE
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
