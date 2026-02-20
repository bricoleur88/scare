#!/bin/bash

source ../utils

ubuntu2404() {
    find /etc/systemd/system -type f -exec chown root:root {} \;
    find /etc/systemd/system -type f -exec chmod o-w {} \;
    ok "fixed startup scripts owner/perms in /etc/systemd/system"
}

run
