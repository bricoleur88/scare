#!/bin/bash

source ../utils

ALLOWED_CRON_USER="${UOS_TARGET_USER:-${UOS_CRON_USER:-root}}"

common() {
    chmod 750 /usr/bin/crontab
    chmod 640 /etc/crontab

    rm -f /etc/cron.deny
    echo "$ALLOWED_CRON_USER" > /etc/cron.allow
    chmod 640 /etc/cron.allow

}


ubuntu2004() {
    common

    if [ "$ALLOWED_CRON_USER" != "root" ]; then
        usermod -aG crontab "$ALLOWED_CRON_USER"
    fi
    chown root:crontab /etc/cron.allow
}

ubuntu2404() {
    ubuntu2004
}

run
