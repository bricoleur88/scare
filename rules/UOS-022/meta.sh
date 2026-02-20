TITLE="/etc/services 파일 소유자 및 권한 설정"
RISK="services 파일의 접근권한이 적절하지 않을 경우 비인가 사용자가 운영 포트 번호를 변경하여 정상적인 서비스를 제한하거나, 허용되지 않은 포트를 오픈 하여 악성 서비스를 의도적으로 실행할 수 있음"
CONDITION="/etc/services 파일의 소유자가 root(또는 bin, sys)이고, 권한이 644 이하 인 경우"
