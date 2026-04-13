ubuntu 24.04에서는 lp 계정 삭제 후 진행되는 apt 패키지 설치시 문제가 발생하여 다음 조치를 추가로 진행하도록 추가
    sudo dpkg-statoverride --remove /var/log/hp/tmp 