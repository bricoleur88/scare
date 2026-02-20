#!/bin/bash

source ../utils

common() {
    echo "ALL: ALL" > /etc/hosts.deny
    echo "sshd: ALL" > /etc/hosts.allow
}


ubuntu2004() {
    common

    ufw allow ssh
    ufw allow 80/tcp
    ufw allow 81/tcp
    ufw allow 8000/tcp
    ufw allow 9000/tcp
    ufw allow 8201/tcp
    ufw allow 8202/tcp
    ufw allow 8203/tcp
    ufw allow 9201/tcp
    ufw allow 1947/udp
    ufw allow 1947/tcp
    ufw allow 1948/tcp
    ufw allow 13824/tcp
    ufw allow 13825/tcp
    ufw enable
}

ubuntu2404() {
    common

    ufw allow ssh
    ufw allow 80/tcp
    ufw allow 81/tcp
    # please check the port number you want to open
    # ufw allow 8000/tcp
    ufw enable

}

run
