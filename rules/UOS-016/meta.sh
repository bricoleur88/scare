TITLE="/etc/passwd 파일 소유자 및 권한 설정"
RISK="관리자(root) 외 사용자가 /etc/passwd 파일의 사용자 정보를 변조하여 shell 변경, 사용자 추가/삭제 등 root를 포함한 사용자 권한 획득 가능"
CONDITION="/etc/passwd 파일의 소유자가 root이고, 권한이 644 이하인 경우"
