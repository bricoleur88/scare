#!/bin/bash

source ../utils

# KISA 2026 U-39 판단 기준: "불필요한 NFS 서비스 관련 데몬이 비활성화된 경우" 양호
#   - 패키지 설치 여부가 아니라 데몬의 활성 상태로 판정한다.
#   - 공유를 내보내고 있거나(서버) 마운트해서 쓰고 있으면(클라이언트) 필요 여부를
#     스크립트가 판단할 수 없으므로 MANUAL 로 안내한다. (사용 시 U-40 의 접근 통제 적용)
ubuntu2004() {
    local exports mounts
    exports=$(nfs_active_exports)
    mounts=$(nfs_client_mounts)

    # 1) NFS 서버 데몬
    if nfs_server_active; then
        if [ -n "$exports" ]; then
            manual "NFS server is running and exports directories. confirm it is required (if so, apply U-40 access control)"
            printf '%s\n' "$exports"
        else
            not_ok "NFS server daemon is running but exports nothing (unnecessary service)"
        fi
    elif nfs_server_enabled; then
        if [ -n "$exports" ]; then
            manual "NFS server is enabled at boot and has exports. confirm it is required (if so, apply U-40 access control)"
        else
            not_ok "NFS server is enabled at boot but exports nothing (unnecessary service)"
        fi
    else
        ok "NFS server daemon is not running and not enabled"
    fi

    # 2) NFS 클라이언트 (nfs-common 만 설치된 경우는 공유를 내보내지 않으므로 취약이 아님)
    if [ -n "$mounts" ]; then
        manual "NFS shares are mounted on this host. confirm they are required"
        printf '%s\n' "$mounts"
    else
        ok "no NFS share is mounted"
    fi

    # 3) 서버도 마운트도 없는데 보조 데몬만 떠 있는 경우
    if ! nfs_server_active && [ -z "$mounts" ] && pgrep -x rpc.statd >/dev/null 2>&1; then
        warn "rpc.statd is running without NFS server or mounts. stop it if unused: systemctl disable --now rpc-statd"
    fi
}

ubuntu2404() {
    ubuntu2004
}

run
