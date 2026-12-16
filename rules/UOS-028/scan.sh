#!/bin/bash

source ../utils


port_should_be_open() {
    # for Ubuntu 20.04, 24.04 ufw

    PROTOCOL=$1
    PORT=$2

    MATCH_RESULT=$(iptables -nL ufw-user-input | grep "^ACCEPT\s.* $PROTOCOL dpt:$PORT")
    if [ -z "${MATCH_RESULT}" ];then
        not_ok "$FUNCNAME : $PROTOCOL $PORT"
    else
        ok "$FUNCNAME : $PROTOCOL $PORT"
    fi
}

common() {
    file_should_contain /etc/hosts.deny "^ALL:\s+ALL"
    # sshd 허용 대역은 사이트마다 다르므로(ALL 또는 특정 IP 대역) 항목 존재 여부만 확인한다
    file_should_contain /etc/hosts.allow "^sshd:"
}


ubuntu2004() {
    common

    # 접속을 허용할 특정 호스트 정보는 설치 과정에서 알 수 없기 떄문에 사이트에서 직접 설정 필요
    # in this script, set to open specific port from anywhere.

    # ~$ sudo  iptables -nL ufw-user-input
    # Chain ufw-user-input (1 references)
    # target     prot opt source               destination
    # ACCEPT     tcp  --  0.0.0.0/0            0.0.0.0/0            tcp dpt:22
    # ACCEPT     tcp  --  0.0.0.0/0            0.0.0.0/0            tcp dpt:80
    # ACCEPT     tcp  --  0.0.0.0/0            0.0.0.0/0            tcp dpt:8000
    # ACCEPT     tcp  --  0.0.0.0/0            0.0.0.0/0            tcp dpt:8203
    # ACCEPT     udp  --  0.0.0.0/0            0.0.0.0/0            udp dpt:1947
    # ACCEPT     tcp  --  0.0.0.0/0            0.0.0.0/0            tcp dpt:1947
    # ACCEPT     tcp  --  0.0.0.0/0            0.0.0.0/0            tcp dpt:1948
    # ACCEPT     tcp  --  0.0.0.0/0            0.0.0.0/0            tcp dpt:13824

    port_should_be_open tcp 22
    port_should_be_open tcp 80



    MATCH_RESULT=$(
        iptables -nL ufw-user-input |\
        grep -v "^Chain ufw-user-input" |\
        grep -v "^target" |\
        grep -v "tcp dpt:22" |\
        grep -v "tcp dpt:80" |\
        grep -v "tcp dpt:81"
    )

    if [ -z "${MATCH_RESULT}" ];then
        ok "no more open port"
    else
        not_ok "more open port:"
        printf "${MATCH_RESULT}\n"
    fi
}

ubuntu2404() {
    common
    # 접속을 허용할 특정 호스트 정보는 설치 과정에서 알 수 없기 떄문에 사이트에서 직접 설정 필요
    # in this script, set to open specific port from anywhere.

    # ~$ sudo  iptables -nL ufw-user-input
    # Chain ufw-user-input (1 references)
    # target     prot opt source               destination
    # ACCEPT     tcp  --  0.0.0.0/0            0.0.0.0/0            tcp dpt:22
    # ACCEPT     tcp  --  0.0.0.0/0            0.0.0.0/0            tcp dpt:80
    
    #임의 추가한 포트들을 같은 패턴으로 명시하세요.
    port_should_be_open tcp 22
    port_should_be_open tcp 80
    port_should_be_open tcp 81



    MATCH_RESULT=$(
        iptables -nL ufw-user-input |\
        grep -v "^Chain ufw-user-input" |\
        grep -v "^target" |\
        #임의 추가한 포트들을 명시하세요.
        grep -v "tcp dpt:22" |\
        grep -v "tcp dpt:80" |\
        grep -v "tcp dpt:81"

    )

    if [ -z "${MATCH_RESULT}" ];then
        ok "no more open port"
    else
        #not_ok "more open port:"
        manual "more open port:"
        printf "${MATCH_RESULT}\n"
    fi
}

run
