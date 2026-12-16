#!/bin/bash

source ../utils

common() {
    NOUSER_FILE_LIST=$(find_orphan_files -nouser)
    NOGROUP_FILE_LIST=$(find_orphan_files -nogroup)

    if [ -z "${NOUSER_FILE_LIST}" ];then
        ok "no user file not found"
    else
        warn "no user file list"
        printf '%s\n' "${NOUSER_FILE_LIST}"
    fi

    if [ -z "${NOGROUP_FILE_LIST}" ];then
        ok "no group file not found"
    else
        warn "no group file list"
        printf '%s\n' "${NOGROUP_FILE_LIST}"
    fi
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
