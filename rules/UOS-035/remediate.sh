#!/bin/bash

source ../utils


ubuntu2004() {
    if [ -f /etc/vsftpd.conf ];then
        sed -i 's/^anonymous_enable=.*/anonymous_enable=NO/' /etc/vsftpd.conf
        systemctl restart vsftpd
    fi
}

ubuntu2404() {
    ubuntu2004
}

run
