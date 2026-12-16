#!/bin/bash

source ../utils

common() {
    # inetd/xinetd 서비스에 의해 관리되므로 해당 패키지가 설치되어 있지 않다면 OK
    packages_should_not_be_installed $INETD_PACKAGES rsh-server rsh-redone-server
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
