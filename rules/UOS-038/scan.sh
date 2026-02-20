#!/bin/bash

source ../utils

common() {
    # Dos 공격에 취약한 서비스 목록
    # echo    : inetd 에 의해 관리됨
    # discard : inetd 에 의해 관리됨
    # daytime : inetd 에 의해 관리됨
    # chargen : inetd 에 의해 관리됨
    # ntp    : 상황에 따라 필요한 서비스
    # dns    : 상황에 따라 필요한 서비스
    # snmp   : 상황에 따라 필요한 서비스
    # smtp   : 상황에 따라 필요한 서비스

    # echo/discard/daytime/chargen 서비스만 점검 대상
    package_should_not_be_installed inetd
    package_should_not_be_installed xinetd
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
