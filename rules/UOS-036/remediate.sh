#!/bin/bash

source ../utils


ubuntu2004() {
    packages_remove_if_installed $INETD_PACKAGES rsh-server rsh-redone-server
}

ubuntu2404() {
    ubuntu2004
}

run
