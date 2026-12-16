#!/bin/bash

source ../utils

# 점검 대상 (KISA 2026: readlink -f 로 실제 파일을 확인)
#   - /etc/systemd/system 아래의 unit 파일과, 심볼릭 링크가 가리키는 실제 unit 파일
#   - /etc/init.d, /etc/rc*.d 의 스크립트 (링크는 실제 파일로 해석)
_startup_script_files() {
    {
        find /etc/systemd/system -xdev \( -type f -o -type l \) -print 2>/dev/null
        find /etc/init.d /etc/rc?.d /etc/rcS.d -xdev \( -type f -o -type l \) -print 2>/dev/null
    } | while IFS= read -r f; do
        real=$(readlink -f -- "$f" 2>/dev/null)
        # mask 된 unit(/dev/null), 깨진 링크 제외
        [ -f "$real" ] && echo "$real"
    done | sort -u
}

_check_startup_scripts() {
    local bad=0 count=0 f owner mode

    while IFS= read -r f; do
        count=$((count + 1))
        owner=$(stat -c%U "$f")
        mode=$(stat -c%a "$f")
        if [ "$owner" != "root" ]; then
            not_ok "$f owner=$owner"
            bad=1
        fi
        if (( 8#$mode & 8#002 )); then
            not_ok "$f world writable mode=$mode"
            bad=1
        fi
    done < <(_startup_script_files)

    if [ "$count" -eq 0 ]; then
        warn "no startup script found"
    elif [ $bad -eq 0 ]; then
        ok "startup scripts ownership/permissions are secure ($count files)"
    fi
}

ubuntu2404() {
    _check_startup_scripts
}

run
