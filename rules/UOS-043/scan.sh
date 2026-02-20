#!/bin/bash

source ../utils

TITLE="NIS, NIS+ 점검"
RISK="보안상 취약한 서비스인 NIS를 사용하는 경우 비인가자가 타시스템의 root 권한 획득이 가능하므로 사용하지 않는 것이 가장 바람직하나 만약 NIS를 사용해야 하는 경우 사용자 정보보안에 많은 문제점을 내포하고 있는 NIS보 다 NIS+를 사용하는 것을 권장함"
OK_CONDITION="NIS 서비스가 비활성화 되어 있거나, 필요 시 NIS+를 사용하는 경우"

_check_nis() {
    package_should_not_be_installed nis
    package_should_not_be_installed ypserv
    package_should_not_be_installed ypbind
    process_should_not_be_running ypserv
    process_should_not_be_running ypbind
    process_should_not_be_running ypxfrd
    process_should_not_be_running rpc.yppasswdd
    process_should_not_be_running rpc.ypupdated
}


ubuntu2004() {
    _check_nis
}

ubuntu2404() {
    ubuntu2004
}

run
