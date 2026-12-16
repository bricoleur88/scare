#!/bin/bash

source ../utils

# 소유자가 없는 파일은 용도를 확인한 뒤 소유자를 지정하거나 삭제해야 하므로 목록만 출력한다.
# (이전 버전은 cups 패키지 제거, fwupd 비활성화를 수행했으나 기준과 무관하여 제거함.
#  fwupd 등 systemd DynamicUser 경로와 Docker/containerd 저장소는 탐색에서 제외한다.)
common() {
    NOUSER_FILE_LIST=$(find_orphan_files -nouser)
    NOGROUP_FILE_LIST=$(find_orphan_files -nogroup)

    if [ -n "${NOUSER_FILE_LIST}" ];then
        manual "no user file list. set a valid owner (chown) or remove the file"
        printf '%s\n' "${NOUSER_FILE_LIST}"
    fi

    if [ -n "${NOGROUP_FILE_LIST}" ];then
        manual "no group file list. set a valid group (chgrp) or remove the file"
        printf '%s\n' "${NOGROUP_FILE_LIST}"
    fi

    if [ -z "${NOUSER_FILE_LIST}" ] && [ -z "${NOGROUP_FILE_LIST}" ];then
        ok "no orphan file found"
    fi
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
