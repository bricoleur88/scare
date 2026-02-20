#!/bin/bash

source ../utils

common() {
    package_should_not_be_installed sendmail
    package_should_not_be_installed postfix

    file_should_not_exist /etc/mail/sendmail.cf
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
