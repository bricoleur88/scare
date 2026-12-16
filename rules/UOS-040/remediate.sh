#!/bin/bash

source ../utils

common() {
    if [ ! -f /etc/exports ] || ! grep -Eq '^[[:space:]]*[^#[:space:]]' /etc/exports; then
        ok "no exported directory (NFS share unused)"
        return
    fi

    chown root /etc/exports
    # 644 를 초과하는 권한 비트만 제거
    chmod u-x,g-wx,o-wx /etc/exports
    ok "/etc/exports owner=root mode=$(stat -c%a /etc/exports)"

    # 공유 대상 호스트는 사이트마다 다르므로 직접 지정해야 한다
    manual "check /etc/exports. every export must list specific clients, e.g. /data 10.0.0.5(ro,root_squash)"
    grep -Ev '^[[:space:]]*(#|$)' /etc/exports
}


ubuntu2004() {
    common
}

ubuntu2404() {
    common
}

run
