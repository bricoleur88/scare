#!/bin/bash

source ../utils

common() {
    # "의심스러운 숨겨진 파일" 를 정의하기 어려움
    manual "suspicious hidden file not found"
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
