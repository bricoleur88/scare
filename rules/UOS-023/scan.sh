#!/bin/bash

source ../utils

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
            
            if [[ $MODE =~ "s" ]];then
                not_ok "file_should_be_mode_without_setuid : $MODE $FILE"
            else
                ok "file_should_be_mode_without_setuid : $MODE $FILE"
            fi
        fi
    done
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
