#!/bin/bash

source ../utils

common() {
    DUP_GID=$(cut -d: -f3 /etc/passwd | sort -n | uniq -d)
    [ -n $DUP_GID ] && manual "Duplicated GID : $DUP_GID"
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
