#!/bin/bash

source ../utils

FTP_USER_FILES="/etc/ftpusers /etc/ftpd/ftpusers /etc/vsftpd/ftpusers /etc/vsftpd/user_list /etc/vsftpd.ftpusers /etc/vsftpd.user_list"

_add_root_deny() {
    local found=0
    local f

    for f in $FTP_USER_FILES; do
        if [ -f "$f" ]; then
            found=1
            if ! egrep -q '^root([[:space:]]|$)' "$f"; then
                echo "root" >> "$f"
            fi
            chown root:root "$f"
            chmod 640 "$f"
            ok "enforced root deny in $f"
        fi
    done

    if [ "$found" -eq 0 ]; then
        warn "no ftp user control file found. if ftp is enabled, create ftpusers/user_list and add root"
    fi
}


ubuntu2004() {
    _add_root_deny
}

ubuntu2404() {
    ubuntu2004
}

run
