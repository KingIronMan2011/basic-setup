#!/usr/bin/env bats

setup() {
    APP_ROOT="$(
        cd -- "${BATS_TEST_DIRNAME}/.." &&
            pwd -P
    )"

    source "${APP_ROOT}/lib/constants.sh"
    source "${APP_ROOT}/lib/logging.sh"
}

@test "log timestamp uses UTC ISO 8601 format" {
    run log_timestamp

    [ "$status" -eq 0 ]

    local pattern='^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$'

    [[ "$output" =~ $pattern ]]
}

@test "info messages contain the correct log level" {
    run log_info "Testing information"

    [ "$status" -eq 0 ]
    [[ "$output" == *"[INFO] Testing information"* ]]
}

@test "success messages contain the correct log level" {
    run log_success "Operation completed"

    [ "$status" -eq 0 ]
    [[ "$output" == *"[SUCCESS] Operation completed"* ]]
}

@test "warning messages contain the correct log level" {
    run log_warn "Testing warning"

    [ "$status" -eq 0 ]
    [[ "$output" == *"[WARN] Testing warning"* ]]
}

@test "error messages contain the correct log level" {
    run log_error "Testing error"

    [ "$status" -eq 0 ]
    [[ "$output" == *"[ERROR] Testing error"* ]]
}

@test "debug messages are disabled by default" {
    BASIC_SETUP_DEBUG=0

    run log_debug "Debug information"

    [ "$status" -eq 0 ]
    [ -z "$output" ]
}

@test "debug messages can be enabled" {
    BASIC_SETUP_DEBUG=1

    run log_debug "Debug information"

    [ "$status" -eq 0 ]
    [[ "$output" == *"[DEBUG] Debug information"* ]]
}

@test "invalid log levels are rejected" {
    run log_write INVALID "Testing invalid level"

    [ "$status" -eq 2 ]
}

@test "multiline log messages are escaped" {
    run log_info $'First line\nSecond line'

    [ "$status" -eq 0 ]
    [[ "$output" == *'First line\nSecond line'* ]]
    [ "${#lines[@]}" -eq 1 ]
}
