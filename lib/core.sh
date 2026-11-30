#!/usr/bin/env bash

if [[ "${BASIC_SETUP_CORE_LOADED:-false}" == "true" ]]; then
    return 0
fi

readonly BASIC_SETUP_CORE_LOADED=true

# Return the application version.
get_version() {
    local version_file="${APP_ROOT}/VERSION"
    local version=""

    if [[ ! -r "$version_file" ]]; then
        printf 'unknown\n'
        return "$EXIT_FAILURE"
    fi

    if ! IFS= read -r version < "$version_file" && [[ -z "$version" ]]; then
        printf 'unknown\n'
        return "$EXIT_FAILURE"
    fi

    if [[ -z "$version" ]]; then
        printf 'unknown\n'
        return "$EXIT_FAILURE"
    fi

    printf '%s\n' "$version"
}

# Check whether a command is available.
command_exists() {
    local command="${1:-}"

    [[ -n "$command" ]] || return 1

    command -v "$command" > /dev/null 2>&1
}

# Check whether the current process has root privileges.
is_root() {
    [[ "$EUID" -eq 0 ]]
}

# Require root privileges for an operation.
require_root() {
    if ! is_root; then
        printf 'Error: this operation requires root privileges.\n' >&2
        printf 'Run the command using sudo or as root user.\n' >&2

        return "$EXIT_PERMISSION_DENIED"
    fi

    return "$EXIT_SUCCESS"
}

# Check whether the current operating system is Linux.
is_linux() {
    [[ "$OSTYPE" == linux* ]]
}

# Require a Linux environment.
require_linux() {
    if ! is_linux; then
        printf 'Error: %s requires Linux.\n' "$APP_NAME" >&2

        return "$EXIT_UNSUPPORTED_SYSTEM"
    fi

    return "$EXIT_SUCCESS"
}

# Check whether the current Bash version is supported.
check_bash_version() {
    local major="${BASH_VERSINFO[0]}"
    local minor="${BASH_VERSINFO[1]}"

    if ((major > APP_MIN_BASH_MAJOR)); then
        return "$EXIT_SUCCESS"
    fi

    if ((major == APP_MIN_BASH_MAJOR && \
        minor >= APP_MIN_BASH_MINOR)); then
        return "$EXIT_SUCCESS"
    fi

    printf 'Error: Bash %d.%d or newer is required.\n' \
        "$APP_MIN_BASH_MAJOR" \
        "$APP_MIN_BASH_MINOR" >&2

    printf 'Detected Bash version: %s\n' "$BASH_VERSION" >&2

    return "$EXIT_UNSUPPORTED_SYSTEM"
}

# Verify that all specified commands are available.
require_commands() {
    local dependency
    local -a missing=()

    for dependency in "$@"; do
        if ! command_exists "$dependency"; then
            missing+=("$dependency")
        fi
    done

    if ((${#missing[@]} > 0)); then
        printf 'Error: missing dependencies:\n' >&2
        printf '  - %s\n' "${missing[@]}" >&2

        return "$EXIT_MISSING_DEPENDENCY"
    fi

    return "$EXIT_SUCCESS"
}

# Check whether standard input and output are terminals.
is_interactive() {
    [[ -t 0 && -t 1 ]]
}
