#!/bin/bash

source ../utils

# 공유를 내보내지 않는 NFS 서버만 "불필요한 서비스"로 보고 중지/비활성화한다.
# 공유를 내보내고 있거나 마운트해서 쓰는 경우는 업무상 필요 여부를 확인해야 하므로
# 자동으로 중지하지 않는다.
common() {
    local exports mounts
    exports=$(nfs_active_exports)
    mounts=$(nfs_client_mounts)

    if nfs_server_active || nfs_server_enabled; then
        if [ -n "$exports" ]; then
            manual "NFS server has exports. if it is not required run: systemctl disable --now nfs-server (if required, apply U-40 access control)"
            printf '%s\n' "$exports"
        else
            systemctl disable --now nfs-server 2>/dev/null || systemctl disable nfs-server 2>/dev/null || true
            if nfs_server_active || nfs_server_enabled; then
                not_ok "failed to stop/disable nfs-server"
            else
                ok "stopped and disabled nfs-server (no exports were configured)"
            fi
        fi
    else
        ok "NFS server daemon is not running and not enabled"
    fi

    if [ -n "$mounts" ]; then
        manual "NFS shares are mounted on this host. confirm they are required"
        printf '%s\n' "$mounts"
    fi
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
