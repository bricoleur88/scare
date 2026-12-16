#!/bin/bash

source ../utils


ubuntu2004() {
    packages_remove_if_installed $INETD_PACKAGES tftpd tftpd-hpa atftpd talkd inetutils-talkd
}

ubuntu2404() {
    ubuntu2004
}

run
