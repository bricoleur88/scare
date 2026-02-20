#!/bin/bash

source ../utils


ubuntu2004() {

    package_should_not_be_installed nfs-kernel-server
    package_should_not_be_installed nfs-common

    process_should_not_be_running nfs
    process_should_not_be_running statd
    process_should_not_be_running lockd
    process_should_not_be_running mountd

    file_should_not_exist /etc/exports

}

ubuntu2404() {
    ubuntu2004
}

run
