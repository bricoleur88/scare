#!/bin/bash

source ../utils

ALLOWED_CRON_USER="${UOS_TARGET_USER:-${UOS_CRON_USER:-root}}"

common() {
    file_should_be_mode /usr/bin/crontab 750

    file_should_be_mode /etc/crontab 640
    file_should_be_owned_by /etc/crontab root

    file_should_be_mode /etc/cron.allow 640
    file_should_contain /etc/cron.allow "^${ALLOWED_CRON_USER}$"
}


ubuntu2004() {
    common
    file_should_be_owned_by /etc/cron.allow root

    group_name=$(stat -c%G /etc/cron.allow)
    if [ "$group_name" = "root" ] || [ "$group_name" = "crontab" ]; then
        ok "/etc/cron.allow group is $group_name"
    else
        not_ok "/etc/cron.allow group is $group_name (expected: root or crontab)"
    fi

    if [ "$ALLOWED_CRON_USER" != "root" ]; then
        user_should_be_in_group "$ALLOWED_CRON_USER" crontab
    fi
}

ubuntu2404() {
    ubuntu2004
}

run
