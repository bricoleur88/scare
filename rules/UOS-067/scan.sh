#!/bin/bash

source ../utils

_check_log_files() {
    local bad=0

    # mode가 max보다 더 느슨(더 open)하면 0이 아닌 값을 반환
    _is_more_permissive_than() {
        local mode="$1" max="$2"
        local mode_dec=$((8#$mode))
        local max_dec=$((8#$max))
        (( mode_dec & ~max_dec ))
    }

    while IFS= read -r -d '' f; do
        local owner group perm
        owner=$(stat -c%U "$f")
        group=$(stat -c%G "$f")
        perm=$(stat -c%a "$f")

        # 1) 로그인/접속 기록 DB류 (배포판 기본 정책 존중)
        case "$f" in
            /var/log/wtmp|/var/log/lastlog)
                if [[ "$owner" != "root" || "$group" != "utmp" ]]; then
                    not_ok "$f owner=$owner group=$group (expected root:utmp)"
                    bad=1
                    continue
                fi
                if _is_more_permissive_than "$perm" "0664"; then
                    not_ok "$f mode=$perm (less strict than 664)"
                    bad=1
                fi
                continue
                ;;
            /var/log/btmp)
                if [[ "$owner" != "root" || "$group" != "utmp" ]]; then
                    not_ok "$f owner=$owner group=$group (expected root:utmp)"
                    bad=1
                    continue
                fi
                if _is_more_permissive_than "$perm" "0660"; then
                    not_ok "$f mode=$perm (less strict than 660)"
                    bad=1
                fi
                continue
                ;;
        esac

        # 2-0) auth.log 예외: Ubuntu 기본(syslog 소유) 허용 + 권한은 0640 이하로 보수적으로
        case "$f" in
            /var/log/auth.log)
                if [[ "$owner" != "root" && "$owner" != "syslog" ]]; then
                    not_ok "$f owner=$owner (expected root or syslog for auth.log)"
                    bad=1
                    continue
                fi
                if _is_more_permissive_than "$perm" "0640"; then
                    not_ok "$f mode=$perm (less strict than 640 for auth.log)"
                    bad=1
                fi
                continue
                ;;
        esac

        # 2) 민감 로그: root 소유 + 0640 이하(더 보수적)만 허용
        # 필요하면 패턴 더 추가 가능
        case "$f" in
            /var/log/secure|/var/log/sudo.log|/var/log/faillock*|/var/log/tallylog)
                if [[ "$owner" != "root" ]]; then
                    not_ok "$f owner=$owner (expected root for sensitive log)"
                    bad=1
                    continue
                fi
                if _is_more_permissive_than "$perm" "0640"; then
                    not_ok "$f mode=$perm (less strict than 640 for sensitive log)"
                    bad=1
                fi
                continue
                ;;
        esac

        # 3) 일반 로그: root 또는 syslog 소유 허용 + 0644 이하(더 보수적)만 허용
        if [[ "$owner" != "root" && "$owner" != "syslog" ]]; then
            not_ok "$f owner=$owner (expected root or syslog)"
            bad=1
            continue
        fi

        if _is_more_permissive_than "$perm" "0644"; then
            not_ok "$f mode=$perm (less strict than 644)"
            bad=1
        fi

    done < <(find /var/log -type f -print0 2>/dev/null)

    if [[ $bad -eq 0 ]]; then
        ok "all /var/log files are within policy (Ubuntu-aware; auth.log exception applied)"
    fi

    return $bad
}

ubuntu2404() {
    _check_log_files
}

run
