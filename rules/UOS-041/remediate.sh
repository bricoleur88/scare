#!/bin/bash

source ../utils


ubuntu2004() {
    system disable --now autofs 2>/dev/null
    apt remove -y autofs
}

ubuntu2404() {
    ubuntu2004
}

run
