#!/bin/bash

source ../utils


common() {
    LOGIN_NOT_REQUIRED_USER_LIST='daemon bin sys adm listen nobody nobody4 noaccess diag listen operator games gopher'
    for USER_NAME in $LOGIN_NOT_REQUIRED_USER_LIST
    do
        USER_SHELL=$(egrep -w ^$USER_NAME /etc/passwd | cut -d: -f7)

        # if user not found, it's ok
        [ -z $USER_SHELL ] && continue

        if [ $USER_SHELL != '/usr/sbin/nologin' -o $USER_SHELL != '/bin/false' ];then
            manual "$USER_NAME shell is $USER_SHELL. it should be nologin shell"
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
