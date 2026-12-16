#!/bin/bash

source ../utils

TARGET_USER="${UOS_TARGET_USER:-${SUDO_USER:-root}}"
PROFILE_D_FILE="/etc/profile.d/${TARGET_USER}.sh"
SESSION_TIME_OUT=300
MAX_TIMEOUT=600

_tmout_of() {
    grep -Eos '^[[:space:]]*(export[[:space:]]+|readonly[[:space:]]+)?TMOUT=[0-9]+' "$1" | tail -1 | grep -Eo '[0-9]+$'
}

# 이미 기준(600초 이하)을 만족하는 값은 그대로 두고, 없거나 초과하면 300초로 설정한다.
_set_tmout() {
    local file="$1" value
    value=$(_tmout_of "$file")

    if [ -n "$value" ] && [ "$value" -ge 1 ] && [ "$value" -le "$MAX_TIMEOUT" ]; then
        ok "$file : TMOUT=$value (no change)"
        return
    fi

    if [ -n "$value" ]; then
        sed -i -E "s/^([[:space:]]*(export[[:space:]]+|readonly[[:space:]]+)?TMOUT=)[0-9]+/\1$SESSION_TIME_OUT/" "$file"
    else
        echo "export TMOUT=$SESSION_TIME_OUT" >> "$file"
    fi
    ok "$file : TMOUT=$SESSION_TIME_OUT"
}

common() {
    _set_tmout /etc/profile
    _set_tmout "$PROFILE_D_FILE"
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
