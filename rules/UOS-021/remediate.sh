#!/bin/bash

source ../utils

common() {
    chown root:root /etc/rsyslog.conf
    chmod 640 /etc/rsyslog.conf
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
