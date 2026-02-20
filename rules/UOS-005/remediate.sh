#!/bin/bash

source ../utils

common() {
    # only checking
    stdout_should_be_num_equal "grep -v root /etc/passwd | cut -d: -f3 | grep -c -w 0" 0
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
