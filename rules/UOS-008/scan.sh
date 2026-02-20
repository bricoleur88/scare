#!/bin/bash

source ../utils


ubuntu2004() {
    file_should_contain /etc/group '^root:x:0:$'
}

ubuntu2404() {
    ubuntu2004
}

run
