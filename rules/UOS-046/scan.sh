#!/bin/bash

source ../utils

TITLE="일반사용자의 Sendmail 실행 방지"
RISK="일반 사용자가 q 옵션을 이용해서 메일큐, Sendmail 설정을 보거나 메일큐 를 강제적으로 drop 시킬 수 있어 악의적으로 SMTP 서버의 오류를 발생시 킬 수 있음"
OK_CONDITION="SMTP 서비스 미사용 또는, 일반 사용자의 Sendmail 실행 방지가 설정된 경우"

_check_sendmail_restrictqrun() {
    if [ -f /etc/mail/sendmail.cf ]; then
        file_should_contain /etc/mail/sendmail.cf '^O PrivacyOptions=.*restrictqrun'
    else
        ok "sendmail not in use"
    fi
}

_check_postfix_mailq() {
    if [ -f /etc/postfix/main.cf ]; then
        file_should_contain /etc/postfix/main.cf '^authorized_mailq_users\s*=\s*root$'
    else
        ok "postfix not in use"
    fi
}


ubuntu2004() {
    _check_sendmail_restrictqrun
    _check_postfix_mailq
}

ubuntu2404() {
    ubuntu2004
}

run
