#!/bin/bash

source ../utils

ubuntu2004() {
    bind_restrict_option allow-transfer
}

ubuntu2404() {
    ubuntu2004
}

run
