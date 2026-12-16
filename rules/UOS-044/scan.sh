#!/bin/bash

source ../utils

common() {
    # tftp, talk, ntalk 서비스는 inetd 서비스에 의해 관리되므로 inetd가 설치되어 있지 않다면 OK
    packages_should_not_be_installed $INETD_PACKAGES tftpd tftpd-hpa atftpd talkd inetutils-talkd

    process_should_not_be_running tftp
    process_should_not_be_running talk
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
