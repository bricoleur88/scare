#!/bin/bash

source ../utils

ubuntu2404() {
    find /var/log -type f -exec chown root {} \;
    find /var/log -type f -exec chmod 644 {} \;
    ok "applied owner=root and mode=644 to /var/log files"
}

run
