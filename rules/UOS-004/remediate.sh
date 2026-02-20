#!/bin/bash

source ../utils

common() {
    pwconv
    stdout_should_be_num_equal "grep -v nologin /etc/passwd | cut -d':' -f2 | grep -v -w x -c" 0
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
