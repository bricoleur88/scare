#!/bin/bash

source ../utils

common() {
    package_should_not_be_installed sendmail
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
