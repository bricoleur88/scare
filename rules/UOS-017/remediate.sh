#!/bin/bash

source ../utils

# scan.sh 와 같은 대상: unit 파일/스크립트와, 심볼릭 링크가 가리키는 실제 파일
_startup_script_files() {
    {
        find /etc/systemd/system -xdev \( -type f -o -type l \) -print 2>/dev/null
        find /etc/init.d /etc/rc?.d /etc/rcS.d -xdev \( -type f -o -type l \) -print 2>/dev/null
    } | while IFS= read -r f; do
        real=$(readlink -f -- "$f" 2>/dev/null)
        [ -f "$real" ] && echo "$real"
    done | sort -u
}

ubuntu2404() {
    local fixed=0 f

    while IFS= read -r f; do
        if [ "$(stat -c%U "$f")" != "root" ]; then
            chown root "$f" && fixed=$((fixed + 1))
        fi
        if (( 8#$(stat -c%a "$f") & 8#002 )); then
            chmod o-w "$f" && fixed=$((fixed + 1))
        fi
    done < <(_startup_script_files)

    ok "startup scripts checked (changes applied: $fixed)"
}

run
