#!/bin/bash

source ../utils

TITLE="정책에 따른 시스템 로깅 설정"
RISK="로깅 설정이 되어 있지 않을 경우 원인 규명이 어려우며, 법적 대응을 위한 충분한 증거로 사용할 수 없음"
OK_CONDITION="로그 기록 정책이 정책에 따라 설정되어 수립되어 있으며 보안정책에 따 라 로그를 남기고 있을 경우"


ubuntu2004() {
    file_should_contain /etc/rsyslog.d/50-default.conf '^auth,authpriv\.\*\s+/var/log/auth.log$'
    file_should_contain /etc/rsyslog.d/50-default.conf '^\*.\*;auth,authpriv.none\s+-/var/log/syslog$'
    file_should_contain /etc/rsyslog.d/50-default.conf '^cron\.\*\s+/var/log/cron.log$'
    file_should_contain /etc/rsyslog.d/50-default.conf '^kern\.\*\s+-/var/log/kern.log$'
    file_should_contain /etc/rsyslog.d/50-default.conf '^mail\.\*\s+-/var/log/mail.log$'
}

ubuntu2404() {
    ubuntu2004
}

run
