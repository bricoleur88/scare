#!/bin/bash

source ../utils

_check_snmp_access() {
    if [ ! -f /etc/snmp/snmpd.conf ]; then
        ok "snmpd.conf not found (snmp unused)"
        return
    fi

    egrep -q '^[[:space:]]*com2sec\b' /etc/snmp/snmpd.conf
    has_com2sec=$?
    egrep -q '^[[:space:]]*(rocommunity|rwcommunity)\s+[^[:space:]]+\s+[^[:space:]]+' /etc/snmp/snmpd.conf
    has_community_acl=$?

    if [ $has_com2sec -eq 0 ] || [ $has_community_acl -eq 0 ]; then
        ok "snmp access control configured"
    else
        not_ok "snmp access control not found"
    fi
}

ubuntu2404() {
    _check_snmp_access
}

run
