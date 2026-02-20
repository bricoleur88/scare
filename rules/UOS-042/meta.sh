TITLE="불필요한 RPC 서비스 비활성화"
RISK="버퍼 오버플로우(Buffer Overflow), Dos, 원격실행 등의 취약성이 존재하는 RPC 서비스를 통해 비인가자의 root 권한 획득 및 침해사고 발생 위험이 있 으므로 서비스를 중지하여야 함"
CONDITION="불필요한 RPC 서비스가 비활성화 되어 있는 경우"

# RPC service
# - rpc.cmsd
# - rpc.ttdbserverd
# - sadmind
# - rusersd
# - walld
# - sprayd
# - rstatd
# - rpc.nisd
# - rexd
# - rpc.pcnfsd
# - rpc.statd
# - rpc.ypupdated
# - rpc.rquotad
# - kcms_server
# - cachefsd
