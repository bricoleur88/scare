#!/bin/bash

source ../utils


ubuntu2004() {
    file_should_not_contain /etc/ssh/sshd_config '^PermitRootLogin\s+yes'
}

ubuntu2404() {
    ubuntu2004
}

run
