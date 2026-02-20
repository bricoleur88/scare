#!/bin/bash

source ../utils

common() {
    # tftp, talk, ntalk 서비스는 inetd 서비스에 의해 관리되므로 inetd가 설치되어 있지 않다면 OK
    package_should_not_be_installed inetd
    package_should_not_be_installed xinetd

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
