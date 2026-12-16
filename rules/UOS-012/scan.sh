#!/bin/bash

source ../utils

TARGET_USER="${UOS_TARGET_USER:-${SUDO_USER:-root}}"
PROFILE_D_FILE="/etc/profile.d/${TARGET_USER}.sh"
MAX_TIMEOUT=600

# 최신 리눅스 배포판에서는 /etc/profile 파일 수정 대신 /etc/profile.d/*.sh 에 별도 파일을 생성하여 필요한 값을 설정하도록 되어 있음
# 그러나 보안 지침서가 해당 업데이트 내용을 따라가지 못하여 미적용 항목으로 검출됨
# 그때마다 설명을 해야하는 번거로움을 피하고자 /etc/profile 에도 설정

# 파일에 마지막으로 설정된 TMOUT 값 (없으면 빈 값)
_tmout_of() {
    grep -Eos '^[[:space:]]*(export[[:space:]]+|readonly[[:space:]]+)?TMOUT=[0-9]+' "$1" | tail -1 | grep -Eo '[0-9]+$'
}

# KISA 2026 U-12 판단 기준: Session Timeout 이 600초(10분) 이하
_check_tmout() {
    local file="$1" value
    value=$(_tmout_of "$file")

    if [ -z "$value" ]; then
        not_ok "$file : TMOUT is not set"
    elif [ "$value" -ge 1 ] && [ "$value" -le "$MAX_TIMEOUT" ]; then
        ok "$file : TMOUT=$value (<= $MAX_TIMEOUT)"
    else
        not_ok "$file : TMOUT=$value (expected 1 ~ $MAX_TIMEOUT)"
    fi
}

common() {
    _check_tmout /etc/profile
    _check_tmout "$PROFILE_D_FILE"
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
