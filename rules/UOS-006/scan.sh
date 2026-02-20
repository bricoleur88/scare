#!/bin/bash

source ../utils

common() {
    file_should_be_mode /bin/su 4750
    file_should_be_mode /usr/bin/su 4750

    file_should_be_grouped_into /bin/su wheel
    file_should_be_grouped_into /usr/bin/su wheel
}


ubuntu2004() {
    common
    file_should_contain /etc/pam.d/su '^auth\s+required\s+pam_wheel.so'
}

ubuntu2404() {
    ubuntu2004
}

run
