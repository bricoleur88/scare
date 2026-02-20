#!/bin/bash

source ../utils

common() {
    chown root:root /etc/passwd
    chmod 644 /etc/passwd
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
