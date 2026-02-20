#!/bin/bash

source ../utils

common() {
    # ftp(vsftp) 서비스를 사용하지 않으므로 해당 패키지가 설치되어 있지 않다면 OK
    package_should_not_be_installed ftpd
    package_should_not_be_installed vsftpd
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
