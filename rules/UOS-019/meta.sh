TITLE="/etc/hosts 파일 소유자 및 권한 설정"
RISK="hosts 파일에 비인가자 쓰기 권한이 부여된 경우, 공격자는 hosts파일에 악 의적인 시스템을 등록하여, 이를 통해 정상적인 DNS를 우회하여 악성사이 트로의 접속을 유도하는 파밍(Pharming) 공격 등에 악용될 수 있음"
CONDITION="/etc/hosts 파일의 소유자가 root이고, 권한이 644 이하인 경우"
