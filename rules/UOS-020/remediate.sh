#!/bin/bash

source ../utils


ubuntu2004() {
    if [ -d /etc/xinetd.d ]
    then
        chown -R root:root /etc/xinetd.d
        find /etc/xinetd.d -type f -exec chmod 600 {} \;
    fi

    if [ -f /etc/xinetd.conf ]
    then
        chown root:root /etc/xinetd.conf
        chmod 600 /etc/xinetd.conf
    fi

    if [ -f /etc/inetd.conf ]
    then
        chown root:root /etc/inetd.conf
        chmod 600 /etc/inetd.conf
    fi
}

ubuntu2404() {
    ubuntu2004
}

run
