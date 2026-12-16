#!/bin/bash

source ../utils

# 설치된 메일 서비스만, 그 패키지만 업그레이드한다. (새로 설치하지 않고 다른 패키지는 건드리지 않는다)
_upgrade_mail_packages() {
    local pkg installed=""
    for pkg in postfix exim4-daemon-light exim4-daemon-heavy; do
        is_pkg_installed "$pkg" && installed="$installed $pkg"
    done

    if [ -z "$installed" ]; then
        ok "postfix / exim4 not installed (N/A)"
        return
    fi

    apt-get update || { not_ok "apt-get update failed"; return 1; }

    if DEBIAN_FRONTEND=noninteractive apt-get install -y --only-upgrade $installed; then
        ok "upgraded to the latest available version:$installed"
    else
        not_ok "upgrade failed:$installed"
    fi
}

ubuntu2004() {
    apt remove -y sendmail
    _upgrade_mail_packages
}

ubuntu2404() {
    ubuntu2004
}

run
