#!/bin/bash

source ../utils


ubuntu2004() {
    apt update
    apt install -y bind9 || true
    apt upgrade -y bind9 || true
    warn "verify DNS security advisories after update"
}

ubuntu2404() {
    ubuntu2004
}

run
