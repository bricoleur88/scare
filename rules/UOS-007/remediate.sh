#!/bin/bash

source ../utils


ubuntu2004() {
    userdel -rf lp
    userdel -rf uucp
    userdel -rf nuucp
}

ubuntu2404() {
    ubuntu2004
    # 다음 조치에서 패키지 설치시 에러나는 부분 방지 목적
    sudo dpkg-statoverride --remove /var/log/hp/tmp 
    
}

run