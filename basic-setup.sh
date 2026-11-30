#!/usr/bin/env bash

set -Eeuo pipefail

# Ensure a predictable locale for command outputs.
export LC_ALL=C

# Resolve the application root directory.
APP_ROOT="$(
    cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &&
        pwd -P
)"

readonly APP_ROOT

# Load core libraries.
# shellcheck source=lib/constants.sh
source "${APP_ROOT}/lib/constants.sh"

# shellcheck source=lib/core.sh
source "${APP_ROOT}/lib/core.sh"

# Display application usage.
show_help() {
    cat << EOF
${APP_NAME} - ${APP_DESCRIPTION}

Usage:
    ${APP_NAME} [command] [options]

Commands:
    setup           Start the server setup wizard
    update          Update system packages
    ssh             Configure SSH
    firewall        Configure the firewall
    harden          Apply system security settings
    install         Install software
    audit           Perform a security audit
    rollback        Restore previous configurations

Options:
    -h, --help      Display this help message
    -v, --version   Display the application version

Repository:
    ${APP_REPOSITORY}

License:
    ${APP_LICENSE}

Note:
    This project is currently under development.
    Most commands are not implemented yet.
EOF
}

# Display the application version.
show_version() {
    local version

    version="$(get_version)" || return "$EXIT_FAILURE"

    printf '%s %s\n' "$APP_NAME" "$version"
}

# Placeholder for functionality implemented in future phases.
not_implemented() {
    local command="$1"

    printf 'The "%s" command is not implemented yet.\n' \
        "$command" >&2

    return "$EXIT_FAILURE"
}

# Handle user interruption.
handle_interrupt() {
    printf '\nOperation canceled.\n' >&2

    exit "$EXIT_OPERATION_CANCELED"
}

# Main application dispatcher.
main() {
    local command="${1:---help}"

    check_bash_version || return "$?"

    case "$command" in
        -h | --help | help)
            show_help
            ;;
        -v | --version | version)
            show_version
            ;;
        setup | update | ssh | firewall | harden | install | audit | rollback)
            require_linux || return "$?"

            not_implemented "$command"
            ;;
        *)
            printf 'Error: unknown command "%s".\n' \
                "$command" >&2

            printf 'Run "%s --help" for usage information.\n' \
                "$APP_NAME" >&2

            return "$EXIT_INVALID_ARGUMENTS"
            ;;
    esac
}

trap handle_interrupt INT

main "$@"
