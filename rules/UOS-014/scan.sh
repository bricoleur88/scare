#!/bin/bash

source ../utils

TARGET_USER="${UOS_TARGET_USER:-${SUDO_USER:-root}}"

common() {
    readarray -td: ROOT_PATH_ARRAY <<<"$PATH,"; unset 'ROOT_PATH_ARRAY[-1]'
    for DIR in "${ROOT_PATH_ARRAY[@]}"
    do
        if [ -z "$DIR" -o "$DIR" == "." -o "$DIR" == "./" ];then
            not_ok "invalid dir in PATH for root : \"$DIR\""
        else
            ok "valid   dir in PATH for root : \"$DIR\""
        fi
    done

    # https://stackoverflow.com/a/17864610
    USER_PATH=$(su - "$TARGET_USER" -c env | grep PATH | cut -d'=' -f2 | egrep "$VALUE")

    # https://stackoverflow.com/a/45201229
    readarray -td: a <<<"$USER_PATH,"; unset 'a[-1]'

    for DIR in "${a[@]}"
    do
        if [ -z "$DIR" -o "$DIR" == "." -o "$DIR" == "./" ];then
            not_ok "invalid dir in PATH for $TARGET_USER : \"$DIR\""
        else
            ok "valid   dir in PATH for $TARGET_USER : \"$DIR\""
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
