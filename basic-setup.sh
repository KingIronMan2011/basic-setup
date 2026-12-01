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

# shellcheck source=lib/logging.sh
source "${APP_ROOT}/lib/logging.sh"

# shellcheck source=lib/system.sh
source "${APP_ROOT}/lib/system.sh"

# shellcheck source=lib/tui.sh
source "${APP_ROOT}/lib/tui.sh"

# Display application usage.
show_help() {
    cat << EOF
${APP_NAME} - ${APP_DESCRIPTION}

Usage:
    ${APP_NAME} [command] [options]

Commands:
    menu            Open the interactive main menu
    info            Display system information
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

Environment:
    NO_COLOR=1          Disable colored output
    BASIC_SETUP_DEBUG=1 Enable debug logging

Repository:
    ${APP_REPOSITORY}

License:
    ${APP_LICENSE}

Note:
    Provisioning commands are currently under development.
EOF
}

# Display the application version.
show_version() {
    local version

    version="$(get_version)" || return "$EXIT_FAILURE"

    printf '%s %s\n' "$APP_NAME" "$version"
}

# Display the application header.
show_main_header() {
    local version

    version="$(get_version)" || version="unknown"

    tui_style '1;32'

    printf '  %s' "$APP_NAME"

    tui_reset
    tui_style 90

    printf '  %s\n' "$version"

    tui_reset

    printf '  %s\n' "$APP_DESCRIPTION"

    tui_seperator

    system_print_info

    tui_seperator

    if system_is_supported; then
        tui_style 32
        printf '  [OK] Initial compatibility checks passed\n'
    else
        tui_style 33
        printf '  [WARN] System is not an initial supported target\n'
    fi

    tui_reset
}

# Display detailed system information.
show_system_info() {
    require_linux || return "$?"

    # Use automatic OS detection without a custom os-release path.
    # shellcheck disable=SC2119
    system_detect || return "$?"

    printf '\n System Information\n'

    tui_seperator

    system_print_details

    tui_seperator

    if system_is_supported; then
        printf '  Compatibility: Initial supported target\n'
    else
        printf '  Compatibility: Unsupported target\n'
    fi

    printf '\n'

    return "$EXIT_SUCCESS"
}

# Placeholder for functionality implemented in future phases.
not_implemented() {
    local command="$1"

    printf 'The "%s" command is not implemented yet.\n' \
        "$command" >&2

    return "$EXIT_FAILURE"
}

# Display the interactive main menu.
show_main_menu() {
    require_linux || return "$?"

    if ! tui_can_render; then
        log_error "The main menu requires an interactive terminal."

        return "$EXIT_INVALID_ARGUMENTS"
    fi

    # Use automatic OS detection without a custom os-release path.
    # shellcheck disable=SC2119
    system_detect || return "$?"

    local -a menu_options=(
        "Full server setup"
        "System updates & essential packages"
        "SSH configuration"
        "Firewall configuration"
        "System hardening"
        "Software installer"
        "Security audit"
        "Restore configuration"
        "System information"
        "Exit"
    )

    local -a menu_commands=(
        "setup"
        "update"
        "ssh"
        "firewall"
        "harden"
        "install"
        "audit"
        "rollback"
        "info"
        "exit"
    )

    local -a selection=()
    local operation
    local status

    while true; do
        if tui_select selection \
            "Select an operation" \
            show_main_header \
            "${menu_options[@]}"; then

            operation="${menu_commands[${selection[0]}]}"
        else
            status=$?

            if [[ "$status" -eq "$EXIT_OPERATION_CANCELED" ]]; then
                tui_clear
                printf 'Goodbye!\n'

                return "$EXIT_SUCCESS"
            fi

            return "$status"
        fi

        tui_clear

        case "$operation" in
            exit)
                printf 'Goodbye!\n'

                return "$EXIT_SUCCESS"
                ;;
            info)
                show_system_info || return "$?"
                ;;
            *)
                show_main_header

                printf '\n  '

                not_implemented "$operation" || :
                ;;
        esac

        if ! tui_pause; then
            return "$EXIT_SUCCESS"
        fi
    done
}

# Handle user interruption.
handle_interrupt() {
    tui_reset

    printf '\nOperation canceled.\n' >&2

    exit "$EXIT_OPERATION_CANCELED"
}

# Main application dispatcher.
main() {
    local command="${1:-}"

    check_bash_version || return "$?"

    # Open the TUI by default when running in a terminal.
    # Preserve readable help output for noninteractive execution.
    if [[ $# -eq 0 ]]; then
        if tui_can_render; then
            command="menu"
        else
            command="help"
        fi
    fi

    case "$command" in
        -h | --help | help)
            show_help
            ;;
        -v | --version | version)
            show_version
            ;;
        menu)
            show_main_menu
            ;;
        info)
            show_system_info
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
