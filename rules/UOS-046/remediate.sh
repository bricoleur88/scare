#!/bin/bash

source ../utils

_configure_sendmail_restrictqrun() {
    if [ -f /etc/mail/sendmail.cf ]; then
        if grep -q '^O PrivacyOptions=' /etc/mail/sendmail.cf; then
            sed -i '/^O PrivacyOptions=/ s/$/,restrictqrun/' /etc/mail/sendmail.cf
        else
            echo 'O PrivacyOptions=authwarnings,novrfy,noexpn,restrictqrun' >> /etc/mail/sendmail.cf
        fi
        ok "configured sendmail restrictqrun"
    fi
}

_configure_postfix_mailq() {
    if [ -f /etc/postfix/main.cf ]; then
        if grep -q '^authorized_mailq_users' /etc/postfix/main.cf; then
            sed -i 's/^authorized_mailq_users.*/authorized_mailq_users = root/' /etc/postfix/main.cf
        else
            echo 'authorized_mailq_users = root' >> /etc/postfix/main.cf
        fi
        systemctl restart postfix 2>/dev/null || true
        ok "configured postfix authorized_mailq_users=root"
    fi
}


ubuntu2004() {
    _configure_sendmail_restrictqrun
    _configure_postfix_mailq
}

ubuntu2404() {
    ubuntu2004
}

run
