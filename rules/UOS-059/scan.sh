#!/bin/bash

source ../utils

ubuntu2404() {
    if [ ! -f /etc/snmp/snmpd.conf ]; then
        ok "snmpd.conf not found (snmp unused)"
        return
    fi

    file_should_not_contain /etc/snmp/snmpd.conf '^[[:space:]]*(rocommunity|rwcommunity)\b'

    egrep -q '^[[:space:]]*createUser\b' /etc/snmp/snmpd.conf
    has_create=$?
    egrep -q '^[[:space:]]*(rouser|rwuser)\b' /etc/snmp/snmpd.conf
    has_user=$?

    if [ $has_create -eq 0 ] && [ $has_user -eq 0 ]; then
        ok "snmp v3 user config exists"
    else
        not_ok "snmp v3 user config missing"
    fi
}

run
