#!/bin/bash

source ../utils

# scan.sh 와 같은 기준으로, 권한을 "줄이기만" 한다. (권한 비트를 더하지 않는다)
#   - 일반 로그        : owner root 또는 syslog, mode 644 이하
#   - wtmp/lastlog/btmp: Ubuntu 기본 정책(root:utmp, 664/660) 유지
#   - journal, private : systemd 가 관리 (기본 640 이하) -> 644 초과분만 제거
#
# 이전 버전의 "chown root + chmod 644 일괄 적용"은
#   1) 644 보다 엄격한 파일(btmp 660, journal 640 등)을 오히려 완화하고
#   2) syslog 계정으로 동작하는 rsyslog 가 로그를 쓰지 못하게 할 수 있어 제거함.
ubuntu2404() {
    # 1) 644 를 초과하는 권한 비트(u+x, g+wx, o+wx)만 제거
    find /var/log -xdev -type f \
        ! -path /var/log/wtmp ! -path /var/log/btmp ! -path /var/log/lastlog \
        -perm /0133 -exec chmod u-x,g-wx,o-wx {} +

    # 2) wtmp/lastlog/btmp 는 other 쓰기 권한만 제거 (btmp 는 other 읽기도 제거)
    for f in /var/log/wtmp /var/log/lastlog; do
        [ -f "$f" ] && chmod o-wx "$f"
    done
    [ -f /var/log/btmp ] && chmod o-rwx /var/log/btmp

    ok "tightened /var/log file permissions (no permission bits were added)"

    # syslog 계정이 없는 시스템(최소 설치, 컨테이너)에서는 find 의 "-user syslog" 가 오류로 끝나므로
    # 계정이 있을 때만 조건에 넣는다.
    local not_sys=(! -user root)
    id syslog >/dev/null 2>&1 && not_sys+=(! -user syslog)

    # 3-0) /var/log/installer : OS 설치 프로그램이 남긴 기록으로, 설치 후에는 아무도 쓰지 않는다.
    #      Ubuntu Desktop 설치 프로그램은 일부 파일을 첫 사용자 계정(UID 1000) 소유로 남기므로 root 로 바꾼다.
    if [ -d /var/log/installer ]; then
        local inst
        inst=$(find /var/log/installer -xdev -type f "${not_sys[@]}" 2>/dev/null)
        if [ -n "$inst" ]; then
            find /var/log/installer -xdev -type f "${not_sys[@]}" -exec chown root:root {} +
            ok "installer logs left under a user account are now owned by root:"
            printf '%s\n' "$inst"
        fi
    fi

    # 3) 소유자가 root/syslog 가 아닌 로그는 서비스 계정(mysql, _chrony 등)이 직접 기록하는
    #    파일일 수 있어 자동으로 바꾸지 않고 목록만 출력한다.
    local others
    others=$(find /var/log -xdev -type f "${not_sys[@]}" \
        ! -path '/var/log/journal/*' ! -path '/var/log/private/*' \
        -printf '%u:%g %m %p\n' 2>/dev/null)
    if [ -n "$others" ]; then
        manual "log files not owned by root/syslog. keep them if a service account writes them, otherwise chown root"
        printf '%s\n' "$others"
    fi
}

run
