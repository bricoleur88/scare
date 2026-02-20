TITLE="/etc/shadow 파일 소유자 및 권한 설정"
RISK="shadow파일은 패스워드를 암호화하여 저장하는 파일이며 해당 파일의 암호 화된 해쉬값을 복호화하여(크래킹) 비밀번호를 탈취할 수 있음"
CONDITION="/etc/shadow 파일의 소유자가 root이고, 권한이 400 이하인 경우"
