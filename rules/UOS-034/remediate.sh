#!/bin/bash

source ../utils


ubuntu2004() {
    apt remove -y finger --auto-remove
}

ubuntu2404() {
    ubuntu2004
}

run
