#!/bin/bash

source ../utils

# KISA 2026: NFS 를 사용하지 않거나, 사용 시 접근 통제가 설정되어 있고
#            설정 파일(/etc/exports) 권한이 644 이하
_active_exports() {
    [ -f /etc/exports ] && grep -Ev '^[[:space:]]*(#|$)' /etc/exports
}

ubuntu2004() {
    if [ -z "$(_active_exports)" ]; then
        ok "no exported directory (NFS share unused)"
        return
    fi

    file_should_be_owned_by /etc/exports root

    local mode
    mode=$(stat -c%a /etc/exports)
    if (( 8#$mode & ~8#644 )); then
        not_ok "/etc/exports mode=$mode (less strict than 644)"
    else
        ok "/etc/exports mode=$mode (644 or stricter)"
    fi

    # 클라이언트를 지정하지 않았거나 '*' 로 모든 호스트에 공유한 줄
    local open
    open=$(_active_exports | awk '
        {
            bad = (NF < 2)
            for (i = 2; i <= NF; i++) if ($i ~ /^\*(\(|$)/ || $i ~ /^\(/) bad = 1
            if (bad) print
        }')

    if [ -n "$open" ]; then
        not_ok "export without client restriction (everyone share):"
        printf '%s\n' "$open"
    else
        ok "all exports are restricted to specific clients"
    fi

    if _active_exports | grep -q 'no_root_squash'; then
        warn "no_root_squash is used. verify it is required"
    fi
}

ubuntu2404() {
    ubuntu2004
}

run
