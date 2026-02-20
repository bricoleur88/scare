#!/bin/bash

source ../utils

common() {
    file_should_exist /etc/motd
    file_should_exist /etc/issue
    file_should_exist /etc/issue.net
    file_should_contain /etc/ssh/sshd_config '^Banner /etc/issue.net'

    package_should_not_be_installed telnetd
    package_should_not_be_installed bind9
    package_should_not_be_installed ftpd
    package_should_not_be_installed vsftpd
    package_should_not_be_installed sendmail
    package_should_not_be_installed postfix
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
