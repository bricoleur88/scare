#!/bin/bash

source ../utils

TARGET_USER="${UOS_TARGET_USER:-${SUDO_USER:-root}}"
PROFILE_D_FILE="/etc/profile.d/${TARGET_USER}.sh"

# 최신 리눅스 배포판에서는 /etc/profile 파일 수정 대신 /etc/profile.d/*.sh 에 별도 파일을 생성하여 필요한 값을 설정하도록 되어 있음
# 그러나 보안 지침서가 해당 업데이트 내용을 따라가지 못하여 미적용 항목으로 검출됨
# 그때마다 설명을 해야하는 번거로움을 피하고자 /etc/profile 에도 설정

# Ubuntu 20.04 에서는 /etc/login.defs 파일에 default 022로 이미 적용되어 있음

_check_umask() {
    file_should_contain /etc/profile '^export UMASK=022'
    file_should_contain /etc/profile '^umask 022'
    file_should_contain "$PROFILE_D_FILE" '^export UMASK=022'
    file_should_contain "$PROFILE_D_FILE" '^umask 022'
}


ubuntu2004() {
    _check_umask
}

ubuntu2404() {
    ubuntu2004
}

run
