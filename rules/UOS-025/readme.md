*개선해야할 부분*


조치 방법
world writable 파일 존재 여부를 확인하고 불필요한 경우 제거하도록 설정

조치 시 영향
일반적인 경우 영향 없음

판단 기준
✅ 양호: world writable 파일이 존재하지 않거나, 존재 시 설정 이유를 인지하고 있는 경우
❌ 취약: world writable 파일이 존재하나 설정 이유를 인지하지 못하고 있는 경우

[일반 사용자 쓰기 권한 제거]

world writable 파일 확인
 find / -type f -perm -2 -exec ls -l {} \;

일반 사용자 쓰기 권한 제거
chmod o-w <파일 이름>

불필요한 world writable 파일 제거
rm <파일 이름>


위 가이드는 world writable(666, 777 등)로 만들어진 파일들까지 전부 나오기 때문에 수백~수천 개가 출력될 수 있습니다.

Ubuntu 24.04는 다음과 같은 특성이 있습니다:
/tmp, /var/tmp → 모든 사용자가 쓰기 가능 (정상)
일부 IPC / lock 파일
snap 관련 파일
docker overlay 영역
사용자 홈 디렉터리의 일부 파일
특정 애플리케이션이 의도적으로 666 권한 사용

즉, "world writable = 무조건 취약"이 아닙니다.
실제 보안 점검에서는 보통 다음 경로만 봅니다:

/etc
/bin
/sbin
/usr
/lib
/boot
/var

따라서 
다음 위치에 world writable 파일이 있으면 거의 100% 취약:

/etc/passwd
/etc/shadow
/etc/sudoers
/bin/*
/usr/bin/*
/lib/*
/boot/*

이건 즉시 조치 대상입니다.

권장 명령어는 
(sudo) find /etc /bin /sbin /usr /lib /boot -xdev -type f -perm -0002 -exec ls -l {} \;
✔ 심볼릭 링크 제외 (-type f)
✔ 다른 마운트 제외 (-xdev)
✔ 핵심 영역만 검사

또는

find / -xdev -type f -perm -0002 ! -path "/proc/*" ! -path "/sys/*" ! -path "/dev/*" ! -path "/run/*" ! -path "/tmp/*" ! -path "/var/tmp/*" ! -path "/snap/*" -exec ls -l {} \;
✔ 심볼릭 링크 제외
✔ 가상 파일시스템 제외
✔ tmp 정상 영역 제외

또는 (가장 권장))
find / -xdev -type f -perm -0002 -user root -executable ! -path "/proc/*" ! -path "/sys/*" ! -path "/dev/*" -exec ls -l {} \;
✔ root 소유인 파일만 검사
✔ 실행 가능한 파일만 검사



Ubuntu 24.04에서 실제 취약 판단 기준
✅ 양호
/tmp 1777
/var/tmp 1777
특정 애플리케이션 전용 디렉터리
docker/snap 내부 영역

❌ 취약
시스템 바이너리
설정파일
라이브러리
root 소유 중요파일


보안 점검의 핵심 포인트는
"world writable이 왜 존재하는지 설명 가능하면 양호"

무조건 제거가 아니라
이유가 명확한가?
시스템 동작에 필요한가?
root 소유인가?
sticky bit가 있는가?

를 판단해야 합니다.


조치하는 방법
핵심은:

❗ 무조건 chmod 하지 말 것
❗ 반드시 조건을 좁혀서 조치할 것
❗ 백업 후 조치할 것

/etc /bin /usr /lib /boot 만 조치:
find /etc /bin /sbin /usr /lib /boot -xdev -type f -perm -0002 -exec cp -a {} {}.bak \; -exec chmod o-w {} \;
✔ 심볼릭 링크 제외
✔ 핵심 영역만
✔ 자동 백업 포함

또는 root 소유 + 실행파일 + world writable 만 수정:
find / -xdev -type f -perm -0002 -user root -executable ! -path "/proc/*" ! -path "/sys/*" ! -path "/dev/*" -exec cp -a {} {}.bak \; -exec chmod o-w {} \;

절대 하면 안되는 조치:
chmod -R o-w /
find / -type f -perm -0002 -exec chmod o-w {} \;

이건 /var, docker, 서비스 데이터 영역까지 망가질 수 있습니다.

find /etc /bin /sbin /usr /lib /boot -xdev -type f -perm -0002 -exec sh -c 'cp -a "$1" "$1.bak" && chmod o-w "$1"' _ {} \;

[안내 사항]
docker 운용 환경에서는 
Docker/containerd overlay filesystem 내 이미지 레이어 파일들이 확인될 수 있습니다.
해당 경로에 감지되는 목록은 컨테이너 런타임이 관리하는 내부 스냅샷 저장 영역이며,
호스트 OS의 일반 파일 시스템 보안 점검 대상에 해당하지 않습니다.

해당 파일의 권한을 변경할 경우 컨테이너 무결성 훼손 및 서비스 장애가 발생할 수 있어 점검 대상에서 제외함이 타당합니다.