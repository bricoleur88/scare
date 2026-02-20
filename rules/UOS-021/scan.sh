#!/bin/bash

source ../utils

common() {
    file_should_be_owned_by /etc/rsyslog.conf root
    file_should_be_mode /etc/rsyslog.conf 640
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
