#!/bin/bash

source ../utils

FTP_USER_FILES="/etc/ftpusers /etc/ftpd/ftpusers /etc/vsftpd/ftpusers /etc/vsftpd/user_list /etc/vsftpd.ftpusers /etc/vsftpd.user_list"

_fix_permissions() {
    local f
    local found=0

    for f in $FTP_USER_FILES; do
        if [ -f "$f" ]; then
            found=1
            chown root:root "$f"
            chmod 640 "$f"
            ok "fixed ownership/permissions: $f"
        fi
    done

    if [ "$found" -eq 0 ]; then
        warn "no ftp user control file found. if ftp is enabled, create and manage ftpusers/user_list file"
    fi
}


ubuntu2004() {
    _fix_permissions
}

ubuntu2404() {
    ubuntu2004
}

run
