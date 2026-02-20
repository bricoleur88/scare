TITLE="crontab 설정파일 권한 설정 미흡"
RISK="root 외 일반사용자에게도 crontab 명령어를 사용할 수 있도록 할 경우, 고의 또는 실수로 불법적인 예약 파일 실행으로 시스템 피해를 일으킬 수 있음"
CONDITION="crontab 명령어 일반사용자 금지 및 cron 관련 파일 640 이하인 경우"
