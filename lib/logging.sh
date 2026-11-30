#!/usr/bin/env bash

if [[ "${BASIC_SETUP_LOGGING_LOADED:-false}" == "true" ]]; then
    return 0
fi

readonly BASIC_SETUP_LOGGING_LOADED=true

# Generate a UTC timestamp.
log_timestamp() {
    date -u '+%Y-%m-%dT%H:%M:%SZ'
}

# Write a structured log message to stderr.
log_write() {
    local level="$1"
    shift

    local timestamp
    local message="$*"

    case "$level" in
        DEBUG | INFO | SUCCESS | WARN | ERROR)
            ;;
        *)
            printf 'Invalid log level: %s\n' "$level" >&2
            return "$EXIT_INVALID_ARGUMENT"
            ;;
    esac

    timestamp="$(log_timestamp)" || return "$EXIT_FAILURE"

    # Prevent multiple messages from creating misleading log entries.
    message="${message//$'\n'/\\n}"
    message="${message//$'\r'/\\r}"
    message="${message//$'\033'/\\e}"

    printf '[%s] [%s] %s\n' \
        "$timestamp" \
        "$level" \
        "$message" >&2
}

log_debug() {
    if [[ "${BASIC_SETUP_DEBUG:-0}" == "1" ]]; then
        log_write "DEBUG" "$@"
    fi
}

log_info() {
    log_write "INFO" "$@"
}

log_success() {
    log_write "SUCCESS" "$@"
}

log_warn() {
    log_write "WARN" "$@"
}

log_error() {
    log_write "ERROR" "$@"
}
