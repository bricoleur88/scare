#!/bin/bash

source ../utils


ubuntu2004() {

    user_should_not_exist lp
    user_should_not_exist uucp
    user_should_not_exist nuucp

}

ubuntu2404() {
    ubuntu2004
}

run
