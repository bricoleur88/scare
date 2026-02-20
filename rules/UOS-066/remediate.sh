#!/bin/bash

source ../utils

_ensure_line() {
    local file="$1"
    local line="$2"

    if ! grep -Fxq "$line" "$file"; then
        echo "$line" >> "$file"
    fi
}


ubuntu2004() {
    if [ -f /etc/rsyslog.d/50-default.conf ]; then
        _ensure_line /etc/rsyslog.d/50-default.conf 'auth,authpriv.*                 /var/log/auth.log'
        _ensure_line /etc/rsyslog.d/50-default.conf '*.*;auth,authpriv.none          -/var/log/syslog'
        _ensure_line /etc/rsyslog.d/50-default.conf 'cron.*                          /var/log/cron.log'
        _ensure_line /etc/rsyslog.d/50-default.conf 'kern.*                          -/var/log/kern.log'
        _ensure_line /etc/rsyslog.d/50-default.conf 'mail.*                          -/var/log/mail.log'
        ok "updated /etc/rsyslog.d/50-default.conf"
    else
        warn "/etc/rsyslog.d/50-default.conf not found. verify rsyslog package"
    fi

    systemctl restart rsyslog
}

ubuntu2404() {
    ubuntu2004
}

run
