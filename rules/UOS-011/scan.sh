#!/bin/bash

source ../utils


common() {
    LOGIN_NOT_REQUIRED_USER_LIST='daemon bin sys adm listen nobody nobody4 noaccess diag listen operator games gopher'
    for USER_NAME in $LOGIN_NOT_REQUIRED_USER_LIST
    do
        USER_SHELL=$(egrep -w ^$USER_NAME /etc/passwd | cut -d: -f7)

        # if user not found, it's ok
        [ -z $USER_SHELL ] && continue

        if [ $USER_SHELL == '/usr/sbin/nologin' ];then
            ok "$USER_NAME shell: $USER_SHELL"
        else
            not_ok "$USER_NAME shell: $USER_SHELL"
        fi
    done
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
