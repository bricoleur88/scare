TITLE="FTP 계정 shell 제한"
RISK="불필요한 기본 계정에 쉘(Shell)을 부여할 경우, 공격자에게 해당 계정이 노 출되어 ftp 기본 계정으로 시스템 접근하여 공격이 가능해짐"
CONDITION="ftp 계정에 /bin/false 쉘이 부여되어 있는 경우"
