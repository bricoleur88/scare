#!/bin/bash

source ../utils

TITLE="SNMP 서비스 구동 점검"
RISK="SNMP 서비스로 인하여 시스템의 주요 정보 유출 및 정보의 불법수정이 발 생할 수 있음"
OK_CONDITION="SNMP 서비스를 사용하지 않는 경우"

_check_snmp_disabled() {
    package_should_not_be_installed snmp
    package_should_not_be_installed snmpd
    package_should_not_be_installed net-snmp
    package_should_not_be_installed net-snmp-utils
    process_should_not_be_running snmpd
}


ubuntu2004() {
    _check_snmp_disabled
}

ubuntu2404() {
    ubuntu2004
}

run
