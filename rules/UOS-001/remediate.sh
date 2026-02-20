#!/bin/bash

source ../utils

common() {

    sed -i 's/^#*PermitRootLogin\(\s\+\)[a-zA-Z]*/PermitRootLogin\1no/' /etc/ssh/sshd_config
    systemctl restart sshd
    
}


ubuntu2004() {
    common
    apt remove -y telnetd
}

ubuntu2404() {
    sed -i 's/^\s*PermitRootLogin\s\+.*/PermitRootLogin no/' /etc/ssh/sshd_config
    sudo systemctl daemon-reload
    sudo systemctl restart ssh.socket
    sudo apt remove -y telnetd
}

run
