#!/bin/bash

source ../utils

_disable_nis() {
    systemctl disable --now ypserv ypbind ypxfrd rpcbind 2>/dev/null || true
}


ubuntu2004() {
    _disable_nis
    apt purge -y nis ypserv ypbind || true
    apt autoremove -y || true
}

ubuntu2404() {
    ubuntu2004
}

run
