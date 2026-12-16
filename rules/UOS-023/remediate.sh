#!/bin/bash

source ../utils

_unpackaged_suid_files() {
    find / \
        \( -path /proc -o -path /sys -o -path /run -o -path /dev -o -path /snap \
           -o -path /var/lib/docker -o -path /var/lib/containerd -o -path /var/lib/snapd \
           -o -fstype nfs -o -fstype nfs4 -o -fstype cifs \) -prune \
        -o -type f \( -perm -4000 -o -perm -2000 \) -print 2>/dev/null \
    | while IFS= read -r f; do
        dpkg_known_path "$f" >/dev/null || ls -l "$f"
    done
}

common() {
    for FILE in /sbin/dump /usr/bin/lpq-lpd /usr/bin/newgrp /sbin/restore /usr/bin/lpr /usr/sbin/lpc /sbin/unix_chkpwd /usr/bin/lpr-lpd /usr/sbin/lpc-lpd /usr/bin/at /usr/bin/lprm /usr/sbin/traceroute /usr/bin/lpq /usr/bin/lprm-lpd
    do
        [ -f $FILE ] || continue
        if [[ $(stat -c %A $FILE) =~ [sS] ]]; then
            chmod -s $FILE && ok "removed SUID/SGID: $FILE"
        fi
        # 패키지 업데이트 후에도 권한이 원래대로 돌아가지 않도록 등록
        statoverride_keep_current $FILE
    done

    # 패키지에 속하지 않는 SUID/SGID 파일은 용도를 알 수 없으므로 목록만 출력한다
    local extra
    extra=$(_unpackaged_suid_files)
    if [ -n "$extra" ]; then
        manual "SUID/SGID files that do not belong to any package. remove the bit (chmod -s) unless required:"
        printf '%s\n' "$extra"
    fi
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
