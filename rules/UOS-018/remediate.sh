#!/bin/bash

source ../utils

common() {
    chown root:root /etc/shadow
    chmod 400 /etc/shadow
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
