
# Security Check And RemediatE tool (SCARE) 
(updated 2026-02-11, 20)
(by Hojung Jin / github.com/bricoleur88, jung0984@gmail.com)
SCARE is a security content automation tool for Ubuntu 24.04.
KISA 주요정보통신기반시설 기술적 취약점 분석·평가 방법 상세가이드 2026 기준을 반영한 Ubuntu 24.04에서 동작하는 스크립트입니다.
사용전 몇가지 주의사항이 있으므로 스크립트 실행 전 반드시 주의사항을 숙지하도록 합니다.

## OS

- Support OS
    - Ubuntu 24.04

- Profiles
    - kisa2026
        - Korea Internet & Security Agency
        - Unix/Linux 67 controls (U-01 ~ U-67)

## 주의사항 및 Usage 
- 일부 Hardware 및 시스템의 경우 다음과 같은 문제점이 발생할 수 있음을 확인하였습니다. 

- NVIDIA Driver 및 NVIDIA container toolkit 을 설치하기 전에 스크립트를 실행할 것을 권장
    - apt update에 의한 NIVIDIA container toolkit 에러로 nvidia-smi 정상적인 로드가 되지 않음을 발견
    - 가급적 docker 및 nvidia 관련 설치 전 미리 스크립트 진단 및 조치를 하고 진행할 것을 권장
    - 우분투 24.04 기준 geforce 5090 의 경우 nvidia-drivers autoinstall 을 통한 590-open 버전으로 설치 하면 정상동작 확인

- docker의 경우 docker 명령어가 sudo 권한으로 바뀌게 되므로 후속 조치 -aG 등의 조치 다시 필요.

- scare.zip 압축 해제 후, scare 에 실행 권한
- remediate의 경우 반드시 network online 및 local 에서 실행 
    - (온라인 패키지 설치가 이루어지므로 네트워크 환경 필수)
    - (또한 ssh service 를 restart 하기 때문에 ssh 연결한 상태에서 진행하면 도중에 스크립트가 멈춤)

- remediate 후 ssh 접속이 안 될 경우 재부팅
    - (기존 ssh key가 바뀔 수 있으므로 접속하고자 하는 pc에서는 ssh-kegen -R [ip] 를 수행 후 재시도 할 것)

- 만약 remediate [U-03] 단계에서 faillock activation 관계로 PAM configuration 화면이 나오며, 직접 Enter 키를 눌러주세요. 
    - (현재는 non-interactive 로 구현되어 자동 진행 됨)

- 가끔 재부팅시 ubuntu desktop에서 로그인 화면이 나타나지 않거나 검은화면인 경우가 발생할 경우
 - ubuntu recovery 진입하여 grub 을 통해 wayland -> x11로 바꿔볼 것을 권장
 - nano 또는 vim 편집기로 /etc/gdm3/custom.conf 에서 다음 항목을 찾아 주석 제거후 값을 변경 WaylandEnable=false

```bash
sudo ./scare scan
sudo ./scare remediate

# 위의 커맨드로 실행하여도 OS 계정명을 자동 감지하긴 하지만, OS 계정명도 인자로 전달하는 것을 추천합니다.: OS의 계정 명이 ubuntu 라면
sudo ./scare scan ubuntu
sudo ./scare remediate ubuntu
```
