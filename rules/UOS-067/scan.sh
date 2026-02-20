#!/bin/bash

source ../utils

_check_log_files() {
    bad=0

    while IFS= read -r -d '' f; do
        owner=$(stat -c%U "$f")
        perm=$(stat -c%a "$f")

        # 소유자 root 강제(원하면 유지)
        if [ "$owner" != "root" ]; then
            not_ok "$f owner=$owner (not root)"
            bad=1
            continue
        fi

        # 644보다 느슨한 비트가 있으면 FAIL
        # 허용: owner(any), group(r), other(r) => 0744
        perm_dec=$((8#$perm))
        if (( perm_dec & ~0744 )); then
            not_ok "$f mode=$perm (less strict than 644)"
            bad=1
        fi
    done < <(find /var/log -type f -print0 2>/dev/null)

    if [ $bad -eq 0 ]; then
        ok "all /var/log files mode is 644-or-more-restrictive"
    fi
}

ubuntu2404() {
    _check_log_files
}

run
