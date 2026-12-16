
다음 항목들의 경우는 remediate 후에도 재부팅 scan시 failed로 감지 될 수 있습니다.
[FAILED] /var/log/kern.log owner=syslog (not root)
[FAILED] /var/log/lastlog mode=664 (less strict than 644)
[FAILED] /var/log/syslog owner=syslog (not root)
[FAILED] /var/log/btmp mode=660 (less strict than 644)
[FAILED] /var/log/wtmp mode=664 (less strict than 644)
[FAILED] /var/log/auth.log owner=syslog (not root)
[FAILED] /var/log/ufw.log owner=syslog (not root)
[FAILED] /var/log/cron.log owner=syslog (not root)

rememdiate는 모든 로그 파일을 강제로 root + 644로 변경합니다. 

그러나 재부팅시 Ubuntu 24.04 기본 동작상 다음 경우가 발생함을 확인했습니다.
1) rsyslog가 로그 파일을 생성/재생성
2) logrotate가 create 규칙 적용
3) wtmp/btmp/lastlog는 login subsystem이 관리 

즉, 시스템 정책이 강제 조치를 덮어쓰게 되어 위와 같은 경우들은 예외적 허용이 필요한 것을 인지하였습니다. 

해당 scan 스크립트를 
기존 점검 기준:
owner = root만 허용
mode = 644 이하만 허용

에서 현재는 검사 통과 기준 스크립트 구조를 다음과 같이 바꾸었습니다.
일반 로그       owner root 또는 syslog, mode ≤ 0644
auth.log      owner root 또는 syslog, mode ≤ 0640
wtmp/lastlog	root:utmp, mode ≤ 0664
btmp	        root:utmp, mode ≤ 0660



## v1.0.1 변경

remediate 가 더 이상 모든 로그 파일을 `root` + `644` 로 강제하지 않습니다.

- 644 를 초과하는 권한 비트만 제거합니다. (`btmp` 660, journal 640 처럼 더 엄격한 파일은 그대로 둡니다)
- 소유자는 자동으로 바꾸지 않습니다. `root`/`syslog` 가 아닌 소유자의 로그는 목록만 출력합니다.
- 따라서 remediate 결과와 위 scan 기준이 일치합니다.
