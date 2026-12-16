#!/bin/bash

source ../utils

# KISA 2026 U-47 판단 기준: 릴레이 제한이 설정된 경우 양호
# (메일 서비스를 사용하지 않으면 양호 또는 N/A)
# 패키지 설치 여부가 아니라 릴레이 설정으로 판정한다.

_check_sendmail() {
    if ! is_pkg_installed sendmail && ! is_pkg_installed sendmail-bin && [ ! -f /etc/mail/sendmail.cf ]; then
        ok "sendmail not installed"
        return
    fi

    # Sendmail 8.9 이상은 기본적으로 릴레이가 제한된다. 제한을 푸는 설정이 있는지 확인한다.
    if grep -Eqs "^[[:space:]]*FEATURE\(\`?promiscuous_relay" /etc/mail/sendmail.mc; then
        not_ok "sendmail: promiscuous_relay is enabled in /etc/mail/sendmail.mc (open relay)"
    else
        ok "sendmail: promiscuous_relay is not enabled"
        manual "sendmail is installed. verify /etc/mail/access allows RELAY only for trusted hosts"
    fi
}

_check_postfix() {
    if ! command -v postconf >/dev/null 2>&1; then
        ok "postfix not installed"
        return
    fi

    local mynetworks relay recipient
    mynetworks=$(postconf -h mynetworks 2>/dev/null)
    relay=$(postconf -h smtpd_relay_restrictions 2>/dev/null)
    recipient=$(postconf -h smtpd_recipient_restrictions 2>/dev/null)

    # 1) 신뢰 네트워크가 전체로 열려 있으면 누구나 릴레이할 수 있다
    if echo "$mynetworks" | grep -Eq '(^|[[:space:],])(0\.0\.0\.0/0|::/0|\[::\]/0)([[:space:],]|$)'; then
        not_ok "postfix: mynetworks allows every host ($mynetworks)"
    else
        ok "postfix: mynetworks = $mynetworks"
    fi

    # 2) 신뢰 네트워크 밖에서 온 메일을 다른 도메인으로 넘기지 않도록 하는 규칙
    if echo "$relay $recipient" | grep -Eq '(reject|defer)_unauth_destination'; then
        ok "postfix: relay is restricted (reject/defer_unauth_destination)"
    else
        not_ok "postfix: no reject_unauth_destination in smtpd_relay_restrictions / smtpd_recipient_restrictions"
    fi
}

_check_exim() {
    if is_pkg_installed exim4-daemon-light || is_pkg_installed exim4-daemon-heavy; then
        manual "exim4 is installed. verify relay_from_hosts (dc_relay_nets) lists only trusted networks"
    else
        ok "exim4 not installed"
    fi
}

ubuntu2004() {
    _check_sendmail
    _check_postfix
    _check_exim
}

ubuntu2404() {
    ubuntu2004
}

run
