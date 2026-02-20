#!/bin/bash

source ../utils

TITLE="expn, vrfy 명령어 제한"
RISK="VRFY, EXPN 명령어를 통하여 특정 사용자 계정의 존재유무를 알 수 있고, 사용자의 정보를 외부로 유출 할 수 있음"
OK_CONDITION="SMTP 서비스 미사용 또는, noexpn, novrfy 옵션이 설정되어 있는 경우"

_check_sendmail_vrfy() {
    if [ ! -f /etc/mail/sendmail.cf ]; then
        ok "sendmail.cf not found"
        return
    fi

    file_should_contain /etc/mail/sendmail.cf '^O PrivacyOptions=.*novrfy.*noexpn|^O PrivacyOptions=.*noexpn.*novrfy'
}

_check_postfix_vrfy() {
    if [ ! -f /etc/postfix/main.cf ]; then
        ok "postfix main.cf not found"
        return
    fi

    file_should_contain /etc/postfix/main.cf '^disable_vrfy_command\s*=\s*yes$'
}


ubuntu2004() {
    _check_sendmail_vrfy
    _check_postfix_vrfy
}

ubuntu2404() {
    ubuntu2004
}

run
