#!/bin/bash

source ../utils

_set_sendmail_privacy() {
    if [ -f /etc/mail/sendmail.cf ]; then
        if grep -q '^O PrivacyOptions=' /etc/mail/sendmail.cf; then
            sed -i '/^O PrivacyOptions=/ s/$/,novrfy,noexpn/' /etc/mail/sendmail.cf
        else
            echo 'O PrivacyOptions=authwarnings,novrfy,noexpn' >> /etc/mail/sendmail.cf
        fi
        ok "sendmail novrfy/noexpn configured"
    fi
}

_set_postfix_disable_vrfy() {
    if [ -f /etc/postfix/main.cf ]; then
        if grep -q '^disable_vrfy_command' /etc/postfix/main.cf; then
            sed -i 's/^disable_vrfy_command.*/disable_vrfy_command = yes/' /etc/postfix/main.cf
        else
            echo 'disable_vrfy_command = yes' >> /etc/postfix/main.cf
        fi

        systemctl restart postfix 2>/dev/null || true
        ok "postfix disable_vrfy_command configured"
    fi
}


ubuntu2004() {
    _set_sendmail_privacy
    _set_postfix_disable_vrfy
}

ubuntu2404() {
    ubuntu2004
}

run
