#!/bin/bash

source ../utils

common() {
    file_should_be_owned_by /etc/services root
    file_should_be_mode /etc/services 644
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
