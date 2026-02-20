#!/bin/bash

source ../utils

TITLE="ftp 서비스 확인"
RISK="FTP 서비스는 통신구간이 평문으로 전송되어 계정정보(아이디, 패스워드) 및 전송 데이터의 스니핑이 가능함"
OK_CONDITION="FTP 서비스가 비활성화 되어 있는 경우"

common() {
    package_should_not_be_installed vsftpd
    package_should_not_be_installed proftpd
    process_should_not_be_running vsftpd
    process_should_not_be_running proftpd
    process_should_not_be_running in.ftpd
}


ubuntu2004() {
    common
    package_should_not_be_installed proftpd-basic
    package_should_not_be_installed pure-ftpd
}

ubuntu2404() {
    ubuntu2004
}

run
