TITLE="/etc/(x)inetd.conf 파일 소유자 및 권한 설정"
RISK="(x)inetd.conf 파일에 소유자외 쓰기 권한이 부여된 경우, 일반사용자 권한으 로 (x)inetd.conf 파일에 등록된 서비스를 변조하거나 악의적인 프로그램(서 비스)를 등록할 수 있음"
CONDITION="/etc/inetd.conf 파일의 소유자가 root이고, 권한이 600인 경우"
