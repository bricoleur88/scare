TITLE="DoS 공격에 취약한 서비스 비활성화"
RISK="해당 서비스가 활성화되어 있는 경우 시스템 정보 유출 및 DoS(서비스 거부 공격)의 대상이 될 수 있음"
CONDITION="사용하지 않는 DoS 공격에 취약한 서비스가 비활성화 된 경우"


# Dos 공격에 취약한 서비스 목록
# echo    : inetd 에 의해 관리됨
# discard : inetd 에 의해 관리됨
# daytime : inetd 에 의해 관리됨
# chargen : inetd 에 의해 관리됨
# ntp    : 상황에 따라 필요한 서비스
# dns    : 상황에 따라 필요한 서비스
# snmp   : 상황에 따라 필요한 서비스
# smtp   : 상황에 따라 필요한 서비스
