#!/bin/bash

source ../utils

common() {
    for GRP in $(awk -F: '$4==null' /etc/group | awk -F":" '$3 >= 500' | grep -v "^#" | awk -F: '{print $1}')
    do
        GID_1=$(grep ^$GRP /etc/passwd | cut -d: -f4)
        GID_2=$(grep ^$GRP /etc/group | cut -d: -f3)

        if [ "$GID_1" == "$GID_2" ];then
            ok "\"$GRP\" group has users"
        else
            manual "\"$GRP\" group has no users. if this group isn't be needed, run 'groupdel $GRP' to delete it"
        fi
    done
}


ubuntu2004() {
    common
}

ubuntu2404() {
    ubuntu2004
}

run
