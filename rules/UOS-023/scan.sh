#!/bin/bash

source ../utils

# 패키지에 속하지 않는 SUID/SGID 파일 (애플리케이션이나 사용자가 만든 파일)
# KISA 2026 U-23: "의심스럽거나 특이한 파일에 SUID 권한이 부여된 경우 제거"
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
    CHECK_FILE_LIST="/sbin/dump
                     /usr/bin/lpq-lpd
                     /usr/bin/newgrp
                     /sbin/restore
                     /usr/bin/lpr
                     /usr/sbin/lpc
                     /sbin/unix_chkpwd
                     /usr/bin/lpr-lpd
                     /usr/sbin/lpc-lpd
                     /usr/bin/at
                     /usr/bin/lprm
                     /usr/sbin/traceroute
                     /usr/bin/lpq
                     /usr/bin/lprm-lpd"

    for FILE in $CHECK_FILE_LIST
    do
        if [ -f $FILE ];then
            MODE=$(stat -c %A $FILE)
            
            if [[ $MODE =~ [sS] ]];then
                not_ok "file_should_be_mode_without_setuid : $MODE $FILE"
            else
                ok "file_should_be_mode_without_setuid : $MODE $FILE"
            fi
        fi
    done

    local extra
    extra=$(_unpackaged_suid_files)
    if [ -n "$extra" ]; then
        manual "SUID/SGID files that do not belong to any package. remove the bit (chmod -s) unless required:"
        printf '%s\n' "$extra"
    else
        ok "no SUID/SGID file outside of installed packages"
    fi
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
