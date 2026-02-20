#!/bin/bash

source ../utils

common() {
    chown root:root /etc/hosts
    chmod 600 /etc/hosts
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
