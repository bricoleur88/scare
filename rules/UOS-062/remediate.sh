#!/bin/bash

source ../utils

common() {
    sed -i "s/^#Banner .*/Banner \/etc\/issue.net/" /etc/ssh/sshd_config
    cat > /etc/issue <<EOF

#############################################################
#                 Welcome to this ssh terminal              #
#         All connections are monitored and recorded        #
# Disconnect IMMEDIATELY if you are not an authorized user! #
#############################################################


EOF

    cat > /etc/issue.net <<EOF


#############################################################
#                 Welcome to this ssh terminal              #
#         All connections are monitored and recorded        #
# Disconnect IMMEDIATELY if you are not an authorized user! #
#############################################################



EOF

    cat > /etc/motd <<EOF


#############################################################
#                 Welcome to this ssh terminal              #
#         All connections are monitored and recorded        #
# Disconnect IMMEDIATELY if you are not an authorized user! #
#############################################################



EOF
}


ubuntu2004() {
    common
    systemctl restart sshd
}

ubuntu2404() {
    common
    remove_insecure_packages
    sudo systemctl daemon-reload
    sudo systemctl restart ssh.socket
}

run
