<p align="center">
  <h1 align="center">SCARE</h1>
  <p align="center">
    <strong>Security Check And RemediatE tool</strong><br>
    Ubuntu 24.04 LTS 보안 취약점 자동 점검 및 조치 도구 (I’m scared of security.)
  </p>
  <p align="center">
    <a href="#quick-start">Quick Start</a> &middot;
    <a href="#controls">Controls</a> &middot;
    <a href="#주의사항">주의사항</a> &middot;
    <a href="#license">License</a>
  </p>
</p>

---

## Overview

SCARE는 **KISA 주요정보통신기반시설 기술적 취약점 분석·평가 방법 상세가이드(2026)** 기준을 반영하여, Ubuntu 24.04 LTS에서 보안 점검(`scan`)과 자동 조치(`remediate`)를 수행하는 Bash 기반 도구입니다.

Solution Engineer로 고객(병원)쪽에 Ubuntu 서버를 설치할 때, 기본적인 Ubuntu OS 의 보안조치를 수행할 것을 요구받게 되면 그 항목이 상당히 많아서 리소스가 소모되는 문제가 있었고, KISA 2026 가이드를 참고하여 Ubuntu 24.04 LTS를 커버하는 스크립트를 만들게 되었습니다.

작성자 본인은 보안에 대한 전문적인 교육을 수료했거나, 자격을 가지고 있지 않습니다.

주로 이 스크립트로 점검과 기본적인 조치를 하고, 미조치해야할 사항은 근거를 만들어 제출하여 보안검토를 통과하기 위한 용도로 사용하였던 것입니다.

이 스크립트의 remediate는 KISA의 가이드를 완벽하게 따르지는 않습니다. 왜냐하면 KISA의 2026판 가이드도 최신의 기준으로 가이드 되어있지는 않았고, 서비스에 따라서는 조치하지 않아야할 부분도 있었기 때문입니다.

따라서 본 스크립트는 반복적인 작업을 수월하게 하거나, 간단하게 점검해보는 수준에서의 사용을 권장합니다. 


| 항목 | 내용 |
|------|------|
| **지원 OS** | Ubuntu 24.04 LTS |
| **프로파일** | `kisa2026` — KISA Unix/Linux 67개 항목 (U-01 ~ U-67) |
| **실행 권한** | `root` (sudo) |
| **네트워크** | `remediate` 실행 시 온라인 연결 필수 |

## Quick Start

### Git Clone으로 설치

```bash
# 1. 레포지토리 클론
git clone https://github.com/bricoleur88/scare.git
cd scare

# 2. 실행 권한 부여
chmod +x scare

# 3. 보안 점검 (읽기 전용, 시스템 변경 없음)
sudo ./scare scan

# 4. 보안 조치 (시스템 설정 변경)
sudo ./scare remediate

# OS 계정명을 인자로 전달하는 것을 권장합니다 (예: 계정명이 ubuntu인 경우)
sudo ./scare scan ubuntu
sudo ./scare remediate ubuntu
```

### ZIP 파일로 설치

```bash
# 1. 압축 해제 후 실행 권한 부여
unzip scare.zip
chmod +x scare

# 2. 이후 실행 방법은 위와 동일
sudo ./scare scan ubuntu
sudo ./scare remediate ubuntu
```

### 실행 옵션

| 환경변수 | 설명 |
|----------|------|
| `SCARE_SKIP` | 건너뛸 항목. 공백 또는 쉼표로 구분하며 `UOS-028`, `U-28` 형식 모두 사용 가능 |
| `SCARE_UFW_DOCKER=0` | U-28에서 Docker bridge 네트워크 대역을 ufw에 허용하지 않음 |
| `SCARE_NO_HOLD=1` | remediate 중 GPU 드라이버·커널·컨테이너 런타임 패키지를 hold하지 않음 |
| `SCARE_UU_BLACKLIST=0` | U-64에서 GPU 드라이버·커널·Docker 패키지를 자동 업데이트 대상에서 제외하지 않음 |
| `SCARE_SNMP_ALLOW=<주소>` | U-61에서 출발지 제한이 없는 SNMP community에 지정할 모니터링 서버 주소 |

```bash
# 방화벽(U-28)과 자동 패치(U-64) 항목을 제외하고 조치
sudo SCARE_SKIP="U-28 U-64" ./scare remediate ubuntu
```

- 프로파일 파일(`profiles/kisa2026`)에서 줄 앞에 `#`을 붙여도 해당 항목을 건너뜁니다.
- `remediate`는 시작할 때 변경 대상 설정 파일을 `/var/backups/scare/<날짜_시각>/`에 백업합니다.
- NVIDIA 드라이버 또는 Docker가 감지되면 `remediate` 동안 관련 패키지를 hold하고, 종료 시 조치 전후 상태(드라이버 버전, Docker, 커널 패키지)를 비교해 알려 줍니다.

## Controls

`kisa2026` 프로파일에 포함된 67개 보안 점검 항목입니다.

<details>
<summary><b>계정 관리 (U-01 ~ U-13)</b></summary>

| ID | KISA | 항목 |
|----|------|------|
| UOS-001 | U-01 | root 계정 원격 접속 제한 |
| UOS-002 | U-02 | 비밀번호 관리정책 설정 |
| UOS-003 | U-03 | 계정 잠금 임계값 설정 |
| UOS-004 | U-04 | 비밀번호 파일 보호 |
| UOS-005 | U-05 | root 이외의 UID가 '0' 금지 |
| UOS-006 | U-06 | 사용자 계정 su 기능 제한 |
| UOS-007 | U-07 | 불필요한 계정 제거 |
| UOS-008 | U-08 | 관리자 그룹에 최소한의 계정 포함 |
| UOS-009 | U-09 | 계정이 존재하지 않는 GID 금지 |
| UOS-010 | U-10 | 동일한 UID 금지 |
| UOS-011 | U-11 | 사용자 shell 점검 |
| UOS-012 | U-12 | 세션 종료 시간 설정 |
| UOS-013 | U-13 | 안전한 비밀번호 암호화 알고리즘 사용 |

</details>

<details>
<summary><b>파일 및 디렉터리 관리 (U-14 ~ U-33)</b></summary>

| ID | KISA | 항목 |
|----|------|------|
| UOS-014 | U-14 | root 홈, 패스 디렉터리 권한 및 패스 설정 |
| UOS-015 | U-15 | 파일 및 디렉터리 소유자 설정 |
| UOS-016 | U-16 | /etc/passwd 파일 소유자 및 권한 설정 |
| UOS-017 | U-17 | 시스템 시작 스크립트 권한 설정 |
| UOS-018 | U-18 | /etc/shadow 파일 소유자 및 권한 설정 |
| UOS-019 | U-19 | /etc/hosts 파일 소유자 및 권한 설정 |
| UOS-020 | U-20 | /etc/(x)inetd.conf 파일 소유자 및 권한 설정 |
| UOS-021 | U-21 | /etc/(r)syslog.conf 파일 소유자 및 권한 설정 |
| UOS-022 | U-22 | /etc/services 파일 소유자 및 권한 설정 |
| UOS-023 | U-23 | SUID, SGID, Sticky bit 설정 파일 점검 |
| UOS-024 | U-24 | 사용자, 시스템 환경변수 파일 소유자 및 권한 설정 |
| UOS-025 | U-25 | world writable 파일 점검 |
| UOS-026 | U-26 | /dev에 존재하지 않는 device 파일 점검 |
| UOS-027 | U-27 | $HOME/.rhosts, hosts.equiv 사용 금지 |
| UOS-028 | U-28 | 접속 IP 및 포트 제한 |
| UOS-029 | U-29 | hosts.lpd 파일 소유자 및 권한 설정 |
| UOS-030 | U-30 | UMASK 설정 관리 |
| UOS-031 | U-31 | 홈디렉토리 소유자 및 권한 설정 |
| UOS-032 | U-32 | 홈 디렉토리로 지정한 디렉토리의 존재 관리 |
| UOS-033 | U-33 | 숨겨진 파일 및 디렉토리 검색 및 제거 |

</details>

<details>
<summary><b>서비스 관리 (U-34 ~ U-61)</b></summary>

| ID | KISA | 항목 |
|----|------|------|
| UOS-034 | U-34 | Finger 서비스 비활성화 |
| UOS-035 | U-35 | 공유 서비스에 대한 익명 접근 제한 설정 |
| UOS-036 | U-36 | r 계열 서비스 비활성화 |
| UOS-037 | U-37 | crontab 설정파일 권한 설정 미흡 |
| UOS-038 | U-38 | DoS 공격에 취약한 서비스 비활성화 |
| UOS-039 | U-39 | 불필요한 NFS 서비스 비활성화 |
| UOS-040 | U-40 | NFS 접근 통제 |
| UOS-041 | U-41 | 불필요한 automountd 제거 |
| UOS-042 | U-42 | 불필요한 RPC 서비스 비활성화 |
| UOS-043 | U-43 | NIS, NIS+ 점검 |
| UOS-044 | U-44 | tftp, talk 서비스 비활성화 |
| UOS-045 | U-45 | 메일 서비스 버전 점검 |
| UOS-046 | U-46 | 일반 사용자의 메일 서비스 실행 방지 |
| UOS-047 | U-47 | 스팸 메일 릴레이 제한 |
| UOS-048 | U-48 | expn, vrfy 명령어 제한 |
| UOS-049 | U-49 | DNS 보안 버전 패치 |
| UOS-050 | U-50 | DNS ZoneTransfer 설정 |
| UOS-051 | U-51 | DNS 서비스의 취약한 동적 업데이트 설정 금지 |
| UOS-052 | U-52 | Telnet 서비스 비활성화 |
| UOS-053 | U-53 | FTP 서비스 정보 노출 제한 |
| UOS-054 | U-54 | 암호화되지 않는 FTP 서비스 비활성화 |
| UOS-055 | U-55 | FTP 계정 shell 제한 |
| UOS-056 | U-56 | FTP 서비스 접근 제어 설정 |
| UOS-057 | U-57 | Ftpusers 파일 설정 |
| UOS-058 | U-58 | 불필요한 SNMP 서비스 구동 점검 |
| UOS-059 | U-59 | 안전한 SNMP 버전 사용 |
| UOS-060 | U-60 | SNMP Community String 복잡성 설정 |
| UOS-061 | U-61 | SNMP Access Control 설정 |

</details>

<details>
<summary><b>패치 및 로그 관리 (U-62 ~ U-67)</b></summary>

| ID | KISA | 항목 |
|----|------|------|
| UOS-062 | U-62 | 로그인 시 경고 메시지 설정 |
| UOS-063 | U-63 | sudo 명령어 접근 관리 |
| UOS-064 | U-64 | 주기적 보안 패치 및 벤더 권고사항 적용 |
| UOS-065 | U-65 | NTP 및 시각 동기화 설정 |
| UOS-066 | U-66 | 정책에 따른 시스템 로깅 설정 |
| UOS-067 | U-67 | 로그 디렉터리 소유자 및 권한 설정 |

</details>

## 프로젝트 구조

```
scare
├── scare                  # 메인 실행 스크립트
├── profiles/
│   └── kisa2026           # KISA 2026 프로파일 (67개 항목)
├── rules/
│   ├── utils              # 공용 유틸리티 함수 라이브러리
│   └── UOS-XXX/           # 개별 점검 항목 디렉터리
│       ├── scan.sh        # 점검 스크립트
│       ├── remediate.sh   # 조치 스크립트
│       └── meta.sh        # 메타데이터 (항목명, 위험도, 판단기준)
└── docs/                  # 항목별 상세 문서
```

## 주의사항

> **반드시 실행 전에 아래 내용을 확인하세요.**

### 권장하는 실행 순서
- 이미 서비스가 다수 운용중인 환경이라면 remediate 에는 주의하여야 합니다.
- 가급적 새로 배포되는 환경에서 Ubuntu 설치 후 scan - remediate로 기본적인 조치를 하고, 서비스를 설치하여 scan 을 통해 취약점을 조치해나가면서 scan을 반복하여 항목을 clear 해나가는 방향을 권장합니다. 
- docker 환경과 nvidia driver 설치 환경에서만 테스트가 되어있어 그 외의 환경에서는 remediate 는 사용상 주의가 필요합니다.  
- 특정 항목을 제외하려면 `SCARE_SKIP`을 사용하세요. (위 "실행 옵션" 참고)

### NVIDIA / Docker 환경

v1.0.0에서는 NVIDIA Driver와 Container Toolkit을 SCARE 조치 이후에 설치하도록 안내했습니다. 원인이던 동작을 제거했으므로 이미 설치된 장비에서도 `remediate`를 실행할 수 있습니다.

- **원인**: U-49의 `apt upgrade -y bind9`가 시스템 전체를 업그레이드하여 커널·NVIDIA 드라이버·Container Toolkit 버전이 조치 중에 바뀌었습니다. 현재는 bind9가 설치된 경우에만 bind9만 업그레이드합니다.
- **조치 중 보호**: NVIDIA 드라이버나 Docker가 감지되면 `remediate` 동안 드라이버·커널·컨테이너 런타임 패키지를 hold하고, 끝난 뒤 조치 전후 상태를 비교해 알려 줍니다.
- **자동 업데이트(U-64)**: GPU 드라이버·커널(NVIDIA 장비)과 Docker 패키지를 unattended-upgrades 대상에서 제외합니다(`/etc/apt/apt.conf.d/51scare-unattended-blacklist`). 제외한 패키지는 점검 시간에 수동으로 업데이트하고 재부팅해야 합니다. `SCARE_UU_BLACKLIST=0`으로 끌 수 있습니다.
- **방화벽(U-28)**: Docker가 실행 중이면 bridge 네트워크 대역을 ufw에 허용합니다(컨테이너 → 호스트 통신 유지). `SCARE_UFW_DOCKER=0`으로 끌 수 있습니다.
  - `docker run -p`로 공개한 포트는 ufw를 거치지 않습니다. `scan`의 U-28이 모든 인터페이스로 공개된 컨테이너 포트를 따로 보여 줍니다. 내부용 포트는 `-p 127.0.0.1:포트:포트`로 바인딩하세요.
- **파일 점검(U-15)**: `/var/lib/docker`, `/var/lib/containerd`는 점검 대상에서 제외합니다.
- Docker 환경에서는 `docker` 명령 실행 권한이 변경될 수 있으므로 조치 후 `sudo usermod -aG docker $USER` 등 후속 작업이 필요할 수 있습니다.

위 동작은 Ubuntu 24.04 컨테이너에서 검증했으며, NVIDIA 드라이버가 설치된 실제 장비에서는 검증하지 못했습니다. 처음 적용하는 장비에서는 조치 후 다음을 확인하세요.

```bash
nvidia-smi
docker run --rm --gpus all ubuntu:24.04 nvidia-smi
```

이전 버전으로 조치한 뒤 `nvidia-smi`가 동작하지 않는 장비는 다음 순서로 복구합니다.

1. 재부팅합니다. 드라이버 라이브러리와 커널 모듈의 버전이 어긋난 경우는 재부팅으로 해결됩니다.
2. 여전히 실패하면 `dkms status`로 현재 커널용 모듈이 있는지 확인하고, 없으면 `sudo apt install linux-headers-$(uname -r) && sudo dkms autoinstall`을 실행합니다. 그래도 안 되면 새 커널을 지원하는 드라이버(`nvidia-driver-<version>-open` 등)로 다시 설치합니다.
3. 드라이버가 정상이면 `sudo systemctl restart nvidia-cdi-refresh.service`로 CDI 스펙을 다시 만듭니다.

### SSH 접속

- `remediate` 실행 시 SSH 서비스가 재시작되므로 **SSH 세션이 끊어질 수 있습니다.**
- 따라서 `remediate` 는 SSH와 같은 원격 세션을 통한 사용을 권장하지 않습니다.
- 조치 후 SSH 접속이 되지 않으면 재부팅 후 다시 시도하세요.
- SSH key가 변경될 수 있으므로 접속 PC에서 `ssh-keygen -R [ip]` 실행 후 재시도하세요.

### 데스크톱 환경

- 다음과 같은 방법으로 wayland에서 x11로 전환하신 경우 remediate 를 수행 후 OS 계정 로그인 후 검은 화면이 표시되는 경우가 있습니다:
  - 다음과 같이 Ubuntu Recovery에서 Wayland -> X11로 전환.
  - `/etc/gdm3/custom.conf`에서 `WaylandEnable=false`로 변경.
  - 이 경우는 gnome 렌더링에 시간이 필요한 경우가 있어서 몇분간 기다리거나, 재부팅을 하면 정상적으로 desktop gui가 나타남을 확인하였습니다.

## Author

**Hojung Jin** — [github.com/bricoleur88](https://github.com/bricoleur88) / jung0984@gmail.com

## License

This project is provided as-is for security compliance purposes.
