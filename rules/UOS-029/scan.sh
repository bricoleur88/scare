#!/bin/bash

source ../utils

common() {
    file_should_not_exist /etc/hosts.lpd
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
