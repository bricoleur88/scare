#!/bin/bash

source ../utils

_check_startup_scripts() {
    files=$(find /etc/systemd/system -type f 2>/dev/null)
    if [ -z "$files" ]; then
        warn "no files in /etc/systemd/system"
        return
    fi

    bad=0
    for f in $files; do
        owner=$(stat -c%U "$f")
        mode=$(stat -c%a "$f")
        if [ "$owner" != "root" ]; then
            not_ok "$f owner=$owner"
            bad=1
        fi
        if echo "$mode" | egrep -q '[2367]$'; then
            not_ok "$f world writable mode=$mode"
            bad=1
        fi
    done

    if [ $bad -eq 0 ]; then
        ok "startup scripts ownership/permissions are secure"
    fi
}

ubuntu2404() {
    _check_startup_scripts
}

run
