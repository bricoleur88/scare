#!/bin/bash

source ../utils

common() {
    chown root:root /etc/services
    chmod 644 /etc/services
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
