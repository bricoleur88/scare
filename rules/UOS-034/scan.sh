#!/bin/bash

source ../utils

common() {
    # finger 서비스는 inetd or xinetd에 의해 관리되므로 해당 패키지가 설치되어 있지 않은 경우 OK
    package_should_not_be_installed inetd
    package_should_not_be_installed xinetd
    package_should_not_be_installed finger
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
