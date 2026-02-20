#!/bin/bash

source ../utils

common() {
    sed -i 's/^root:x:0:.*/root:x:0:/' /etc/group
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
