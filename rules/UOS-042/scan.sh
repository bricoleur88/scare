#!/bin/bash

source ../utils

common() {
    # RPC service
    # - rpc.cmsd
    # - rpc.ttdbserverd
    # - sadmind
    # - rusersd
    # - walld
    # - sprayd
    # - rstatd
    # - rpc.nisd
    # - rexd
    # - rpc.pcnfsd
    # - rpc.statd
    # - rpc.ypupdated
    # - rpc.rquotad
    # - kcms_server
    # - cachefsd

    # RPC 서비스는 inetd 에 의해 관리되므로 해당 패키지가 설치되어 있지 않다면 OK
    packages_should_not_be_installed $INETD_PACKAGES
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
