#!/bin/bash

source ../utils

common() {
    if [ -f /etc/exports ];then
        manual "check /etc/exports"
        cat /etc/exports
    fi
}


ubuntu2004() {
    common
}

ubuntu2404() {
    common
}

run
