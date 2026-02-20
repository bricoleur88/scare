#!/bin/bash

source ../utils


ubuntu2004() {
    systemctl disable --now snmpd 2>/dev/null || true
    apt purge -y snmp snmpd || true
    apt autoremove -y || true
}

ubuntu2404() {
    ubuntu2004
}

run
