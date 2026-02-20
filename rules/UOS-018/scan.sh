#!/bin/bash

source ../utils

common() {
    file_should_be_owned_by /etc/shadow root
    file_should_be_mode /etc/shadow 400
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
