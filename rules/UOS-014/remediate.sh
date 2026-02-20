#!/bin/bash

source ../utils

common() {
    manual "remove . or :: from PATH environment"
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
