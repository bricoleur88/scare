#!/bin/bash

source ../utils

TITLE="SNMP 서비스 Community String의 복잡성 설정"
RISK="Community String은 Default로 public, private로 설정된 경우가 많으며, 이 를 변경하지 않으면 이 String을 악용하여 환경설정 파일 열람 및 수정을 통 한 공격, 간단한 정보수집에서부터 관리자 권한 획득 및 Dos공격까지 다양 한 형태의 공격이 가능함"
OK_CONDITION="SNMP Community 이름이 public, private 이 아닌 경우"

_check_snmp_community() {
    if [ ! -f /etc/snmp/snmpd.conf ]; then
        ok "snmpd.conf not found (snmp service likely unused)"
        return
    fi

    if egrep -q '^[[:space:]]*(rocommunity|rwcommunity)[[:space:]]+(public|private)\b' /etc/snmp/snmpd.conf; then
        not_ok "default community string(public/private) found"
    else
        ok "default community string not found"
    fi
}


ubuntu2004() {
    _check_snmp_community
}

ubuntu2404() {
    ubuntu2004
}

run
