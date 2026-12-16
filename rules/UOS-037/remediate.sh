#!/bin/bash

source ../utils

ALLOWED_CRON_USER="${UOS_TARGET_USER:-${UOS_CRON_USER:-root}}"

# 허용 목록 파일에 계정이 없으면 추가한다. (기존에 등록된 계정은 유지)
_allow_user() {
    local file="$1" user="$2"
    touch "$file"
    grep -qx "$user" "$file" || echo "$user" >> "$file"
}

_fix_cron() {
    chmod 750 /usr/bin/crontab
    statoverride_keep_current /usr/bin/crontab
    chown root /etc/crontab
    chmod 640 /etc/crontab

    rm -f /etc/cron.deny
    _allow_user /etc/cron.allow root
    _allow_user /etc/cron.allow "$ALLOWED_CRON_USER"
    chmod 640 /etc/cron.allow

    # /etc/cron.d : cron 이 읽기만 하는 설정 파일 -> root 소유, 640
    if [ -d /etc/cron.d ]; then
        find /etc/cron.d -xdev -type f -exec chown root {} + -exec chmod 640 {} +
    fi

    # /etc/cron.{hourly,daily,weekly,monthly} : run-parts 가 "실행"하는 스크립트이므로
    # 640 으로 바꾸면 실행되지 않는다(logrotate 등). 실행 권한은 유지하고
    # root 외 쓰기 권한과 other 권한만 제거한다. (750 이하)
    local d
    for d in /etc/cron.hourly /etc/cron.daily /etc/cron.weekly /etc/cron.monthly; do
        [ -d "$d" ] || continue
        find "$d" -xdev -type f -exec chown root {} + -exec chmod g-w,o-rwx {} +
    done

    # 사용자별 cron 작업 목록
    if [ -d /var/spool/cron/crontabs ]; then
        find /var/spool/cron/crontabs -xdev -type f -exec chmod g-wx,o-rwx {} +
    fi
}

# at 은 설치되어 있을 때만 조치한다
_fix_at() {
    [ -e /usr/bin/at ] || return 0

    # SUID/SGID 제거 + 750 (root 만 사용)
    chown root:root /usr/bin/at
    chmod 750 /usr/bin/at
    statoverride_keep_current /usr/bin/at

    rm -f /etc/at.deny
    _allow_user /etc/at.allow root
    chown root:root /etc/at.allow
    chmod 640 /etc/at.allow

    local d
    for d in /var/spool/cron/atjobs /var/spool/at; do
        [ -d "$d" ] || continue
        find "$d" -xdev -type f ! -name '.SEQ' -exec chmod g-wx,o-rwx {} +
    done
    ok "at restricted to root (/usr/bin/at 750, /etc/at.allow)"
}

ubuntu2004() {
    _fix_cron
    if [ "$ALLOWED_CRON_USER" != "root" ]; then
        usermod -aG crontab "$ALLOWED_CRON_USER"
    fi
    chown root:crontab /etc/cron.allow
    _fix_at
}

ubuntu2404() {
    ubuntu2004
}

run
