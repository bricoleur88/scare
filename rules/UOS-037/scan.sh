#!/bin/bash

source ../utils

ALLOWED_CRON_USER="${UOS_TARGET_USER:-${UOS_CRON_USER:-root}}"

common() {
    file_should_be_mode /usr/bin/crontab 750

    file_should_be_mode /etc/crontab 640
    file_should_be_owned_by /etc/crontab root

    file_should_be_mode /etc/cron.allow 640
    file_should_contain /etc/cron.allow "^${ALLOWED_CRON_USER}$"
}


ubuntu2004() {
    common
    file_should_be_owned_by /etc/cron.allow root

    group_name=$(stat -c%G /etc/cron.allow)
    if [ "$group_name" = "root" ] || [ "$group_name" = "crontab" ]; then
        ok "/etc/cron.allow group is $group_name"
    else
        not_ok "/etc/cron.allow group is $group_name (expected: root or crontab)"
    fi

    if [ "$ALLOWED_CRON_USER" != "root" ]; then
        user_should_be_in_group "$ALLOWED_CRON_USER" crontab
    fi
}

# mode 가 max 보다 느슨하면 참
_looser_than() { (( 8#$1 & ~8#$2 )); }

_check_files_mode() {
    local dir="$1" max="$2" f mode owner bad=0
    [ -d "$dir" ] || return 0
    while IFS= read -r f; do
        owner=$(stat -c%U "$f"); mode=$(stat -c%a "$f")
        if [ "$owner" != "root" ] || _looser_than "$mode" "$max"; then
            not_ok "$f owner=$owner mode=$mode (expected root, $max or stricter)"
            bad=1
        fi
    done < <(find "$dir" -xdev -type f 2>/dev/null)
    [ $bad -eq 0 ] && ok "$dir files: root, $max or stricter"
}

_check_cron_related() {
    # cron 이 읽기만 하는 설정 파일
    _check_files_mode /etc/cron.d 640
    # run-parts 가 실행하는 스크립트: 실행 권한이 필요하므로 750 이하로 판정
    local d
    for d in /etc/cron.hourly /etc/cron.daily /etc/cron.weekly /etc/cron.monthly; do
        _check_files_mode "$d" 750
    done
}

_check_at() {
    if [ ! -e /usr/bin/at ]; then
        ok "at not installed"
        return
    fi
    local mode
    mode=$(stat -c%a /usr/bin/at)
    if _looser_than "$mode" 750 || [ "${#mode}" -gt 3 ]; then
        not_ok "/usr/bin/at mode=$mode (expected 750 or stricter, no SUID/SGID)"
    else
        ok "/usr/bin/at mode=$mode"
    fi
    if [ -f /etc/at.allow ]; then
        file_should_be_owned_by /etc/at.allow root
        if _looser_than "$(stat -c%a /etc/at.allow)" 640; then
            not_ok "/etc/at.allow mode=$(stat -c%a /etc/at.allow) (expected 640 or stricter)"
        else
            ok "/etc/at.allow mode=$(stat -c%a /etc/at.allow)"
        fi
    else
        not_ok "/etc/at.allow not found (at is not restricted to listed users)"
    fi
}

ubuntu2404() {
    ubuntu2004
    _check_cron_related
    _check_at
}

run
