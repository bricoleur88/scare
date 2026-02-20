#!/bin/bash

source ../utils

common() {
    # 로그인 가능한 계정 목록 확인
    # sync,halt,shutdown 계정은 제외
    #    - https://access.redhat.com/solutions/44682
    #    - https://security.stackexchange.com/questions/187545/remove-sync-user-to-harden-the-system
    #    - https://security.stackexchange.com/questions/121247/default-accounts-shutdown-halt-and-sync-still-shipping
    user_should_not_be_able_to_login sync
    user_should_not_be_able_to_login halt
    user_should_not_be_able_to_login shutdown

    USER_LIST=$(grep -v /sbin/nologin /etc/passwd | grep -v /bin/false | egrep -v -w '^sync|^halt|^shutdown' | cut -d: -f1)

    for U in $USER_LIST
    do
        USER_HOME=$(grep ^$U /etc/passwd | cut -d: -f6)
        dir_should_exist "${USER_HOME}"
        file_should_be_owned_by "${USER_HOME}" "$U"
    done
}


ubuntu2004() {
    common
    usermod --shell /usr/sbin/nologin dcmtk
}

ubuntu2404() {
    ubuntu2004
}

run
