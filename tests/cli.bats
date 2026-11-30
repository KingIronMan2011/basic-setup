#!/usr/bin/env bats

setup() {
    PROJECT_ROOT="$(
        cd -- "${BATS_TEST_DIRNAME}/.." &&
            pwd -P
    )"

    APP="${PROJECT_ROOT}/basic-setup.sh"
}

@test "application displays help without arguments" {
    run bash "$APP"

    [ "$status" -eq 0 ]
    [[ "$output" == *"Usage:"* ]]
}

@test "application supports --help" {
    run bash "$APP" --help

    [ "$status" -eq 0 ]
    [[ "$output" == *"basic-setup"* ]]
    [[ "$output" == *"Commands:"* ]]
}

@test "application supports short help flag" {
    run bash "$APP" -h

    [ "$status" -eq 0 ]
    [[ "$output" == *"Usage:"* ]]
}

@test "application displays the project version" {
    local version

    version="$(cat "${PROJECT_ROOT}/VERSION")"

    run bash "$APP" --version

    [ "$status" -eq 0 ]
    [ "$output" = "basic-setup ${version}" ]
}

@test "application supports short version flag" {
    run bash "$APP" -v

    [ "$status" -eq 0 ]
    [[ "$output" == basic-setup* ]]
}

@test "unknown commands return invalid argument exit code" {
    run bash "$APP" invalid-command

    [ "$status" -eq 2 ]
    [[ "$output" == *"unknown command"* ]]
}

@test "unfinished commands report their implementation status" {
    run bash "$APP" setup

    [ "$status" -eq 1 ]
    [[ "$output" == *"not implemented yet"* ]]
}

@test "unknown command does not require root privileges" {
    run bash "$APP" invalid-command

    [ "$status" -eq 2 ]
}
