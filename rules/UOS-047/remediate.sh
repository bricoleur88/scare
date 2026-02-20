#!/bin/bash

source ../utils


ubuntu2004() {
    apt remove -y sendmail
}

ubuntu2404() {
    ubuntu2004
}

run
