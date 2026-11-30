#!/usr/bin/env bats

setup() {
    APP_ROOT="$(
        cd -- "${BATS_TEST_DIRNAME}/.." &&
            pwd -P
    )"

    TEST_TMPDIR="$(mktemp -d)" || return 1

    source "${APP_ROOT}/lib/constants.sh"
    source "${APP_ROOT}/lib/core.sh"
}

teardown() {
    if [[ -n "${TEST_TMPDIR:-}" && -d "$TEST_TMPDIR" ]]; then
        rm -rf -- "$TEST_TMPDIR"
    fi
}

@test "application constants are available" {
    [ "$APP_NAME" = "basic-setup" ]
    [ "$APP_LICENSE" = "MIT" ]
}

@test "version is loaded from VERSION file" {
    local expected_version

    expected_version="$(cat "${APP_ROOT}/VERSION")"

    run get_version

    [ "$status" -eq 0 ]
    [ "$output" = "$expected_version" ]
}

@test "command_exists detects available commands" {
    run command_exists bash

    [ "$status" -eq 0 ]
}

@test "command_exists rejects nonexistent commands" {
    run command_exists basic-setup-nonexistent-command

    [ "$status" -ne 0 ]
}

@test "command_exists rejects empty input" {
    run command_exists ""

    [ "$status" -ne 0 ]
}

@test "require_commands accepts available dependencies" {
    run require_commands bash printf

    [ "$status" -eq 0 ]
}

@test "require_commands reports missing dependencies" {
    run require_commands bash basic-setup-nonexistent-command

    [ "$status" -eq 5 ]
    [[ "$output" == *"missing dependencies"* ]]
}

@test "require_commands accepts an empty dependency list" {
    run require_commands

    [ "$status" -eq 0 ]
}

@test "current Bash version satisfies minimum requirements" {
    run check_bash_version

    [ "$status" -eq 0 ]
}

@test "is_linux detects the Linux environment" {
    run is_linux

    [ "$status" -eq 0 ]
}

@test "is_root correctly detects current privileges" {
    run is_root

    if [[ "$EUID" -eq 0 ]]; then
        [ "$status" -eq 0 ]
    else
        [ "$status" -ne 0 ]
    fi
}

@test "require_root returns the correct permission status" {
    run require_root

    if [[ "$EUID" -eq 0 ]]; then
        [ "$status" -eq 0 ]
    else
        [ "$status" -eq 4 ]
    fi
}

@test "libraries can be loaded multiple times safely" {
    source "${APP_ROOT}/lib/constants.sh"
    source "${APP_ROOT}/lib/core.sh"

    [ "$APP_NAME" = "basic-setup" ]
}

@test "missing version file returns an error" {
    APP_ROOT="$TEST_TMPDIR"

    run get_version

    [ "$status" -eq 1 ]
    [ "$output" = "unknown" ]
}

@test "version file without trailing newline is supported" {
    APP_ROOT="$TEST_TMPDIR"

    printf '0.1.0-dev' > "${APP_ROOT}/VERSION"

    run get_version

    [ "$status" -eq 0 ]
    [ "$output" = "0.1.0-dev" ]
}

@test "empty version file returns an error" {
    APP_ROOT="$TEST_TMPDIR"

    touch "${APP_ROOT}/VERSION"

    run get_version

    [ "$status" -eq 1 ]
    [ "$output" = "unknown" ]
}
