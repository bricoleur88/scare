#!/bin/bash

source ../utils

common() {
    file_should_be_owned_by /etc/hosts root
    file_should_be_mode /etc/hosts 600
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
