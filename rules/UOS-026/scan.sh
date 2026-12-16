#!/bin/bash

source ../utils

common() {
    # /dev/shm 은 램 디스크다. 기본적으로 world writable 이다.
    # 해당 폴더는 /etc/fstab에 아래와 같이 설정하여 hardening 가능하지만 특정 프로그램 실행이 안될 수도 있다.
    # tmpfs      /dev/shm    tmpfs   defaults,noexec,nodev,nosuid   0 0
    # 충분한 테스트를 못해봤으므로 일단 해당 폴더는 skip
    # /dev/mqueue, /dev/hugepages 도 별도 파일시스템(POSIX mq, hugetlbfs)이므로 제외
    NO_DEVICE_FILE_LIST=$(find /dev \( -path /dev/shm -o -path /dev/mqueue -o -path /dev/hugepages \) -prune -o -type f -print 2>/dev/null)

    if [ -z "${NO_DEVICE_FILE_LIST}" ];then
        ok "no device file not found in /dev"
    else
        not_ok "normal file list in /dev"
        printf '%s\n' "${NO_DEVICE_FILE_LIST}"
    fi

}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
