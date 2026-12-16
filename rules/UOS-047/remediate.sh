#!/bin/bash

source ../utils

_fix_postfix() {
    command -v postconf >/dev/null 2>&1 || return 0

    local mynetworks relay recipient
    mynetworks=$(postconf -h mynetworks 2>/dev/null)
    relay=$(postconf -h smtpd_relay_restrictions 2>/dev/null)
    recipient=$(postconf -h smtpd_recipient_restrictions 2>/dev/null)

    # 릴레이 제한 규칙이 없으면 Postfix 기본 권장값으로 설정
    if ! echo "$relay $recipient" | grep -Eq '(reject|defer)_unauth_destination'; then
        postconf -e 'smtpd_relay_restrictions = permit_mynetworks, permit_sasl_authenticated, defer_unauth_destination'
        if postfix check >/dev/null 2>&1; then
            systemctl try-reload-or-restart postfix 2>/dev/null || true
            ok "postfix: set smtpd_relay_restrictions (defer_unauth_destination)"
        else
            not_ok "postfix check failed after setting smtpd_relay_restrictions"
        fi
    else
        ok "postfix: relay is already restricted"
    fi

    # 허용할 네트워크는 사이트마다 다르므로 자동으로 바꾸지 않는다
    if echo "$mynetworks" | grep -Eq '(^|[[:space:],])(0\.0\.0\.0/0|::/0|\[::\]/0)([[:space:],]|$)'; then
        manual "postfix: mynetworks allows every host. set trusted networks only, e.g. postconf -e 'mynetworks = 127.0.0.0/8 [::1]/128' && postfix reload"
    fi
}

ubuntu2004() {
    apt remove -y sendmail
    _fix_postfix
}

ubuntu2404() {
    ubuntu2004
}

run
