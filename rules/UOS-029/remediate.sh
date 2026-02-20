#!/bin/bash

source ../utils

common() {
    rm -rf /etc/hosts.lpd
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
