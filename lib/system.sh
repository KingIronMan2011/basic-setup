#!/usr/bin/env bash

if [[ "${BASIC_SETUP_SYSTEM_LOADED:-false}" == "true" ]]; then
    return 0
fi

readonly BASIC_SETUP_SYSTEM_LOADED=true

# Detected system properties.
SYS_OS_ID="unknown"
SYS_OS_NAME="unknown"
SYS_OS_VERSION="unknown"
SYS_ARCH="unknown"
SYS_KERNEL="unknown"
SYS_HOSTNAME="unknown"
SYS_PACKAGE_MANAGER="unknown"
SYS_INIT="unknown"

# Read a field from an os-release fiel without executing it.
system_os_field() {
    local file="$1"
    local field="$2"
    local line
    local value

    [[ -r "$file" ]] || return "$EXIT_FAILURE"

    while IFS= read -r line || [[ -n "$line" ]]; do
        if [[ "$line" != "$field="* ]]; then
            continue
        fi

        value="${line#*=}"

        # Strip matching outer quotes.
        case "$value" in
            \"*\")
                value="${value#\"}"
                value="${value%\"}"
                ;;
            \'*\')
                value="${value#\'}"
                value="${value%\'}"
                ;;
        esac

        printf '%s\n' "$value"

        return "$EXIT_SUCCESS"
    done < "$file"

    return "$EXIT_FAILURE"
}

# Detect the package manager associated with the distribution.
system_detect_package_manager() {
    local distribution="$1"

    case "$distribution" in
        debian | ubuntu)
            if command_exists "apt-get"; then
                printf 'apt\n'
                return "$EXIT_SUCCESS"
            fi
            ;;
        fedora | rocky | almalinux | rhel)
            if command_exists "dnf"; then
                printf 'dnf\n'
                return "$EXIT_SUCCESS"
            fi
            ;;
        arch)
            if command_exists "pacman"; then
                printf 'pacman\n'
                return "$EXIT_SUCCESS"
            fi
            ;;
        alpine)
            if command_exists "apk"; then
                printf 'apk\n'
                return "$EXIT_SUCCESS"
            fi
            ;;
    esac

    printf 'unknown\n'
}

# Identify the running init process.
system_detect_init() {
    local process_file="${1:-/proc/1/comm}"
    local process=""

    if [[ ! -r "$process_file" ]]; then
        printf 'unknown\n'
        return "$EXIT_SUCCESS"
    fi

    if ! IFS= read -r process < "$process_file"; then
        if [[ -z "$process" ]]; then
            printf 'unknown\n'
            return "$EXIT_SUCCESS"
        fi
    fi

    case "$process" in
        systemd)
            printf 'systemd\n'
            ;;
        openrc-init | openrc)
            printf 'openrc\n'
            ;;
        runit)
            printf 'runit\n'
            ;;
        s6-svscan)
            printf 's6\n'
            ;;
        init)
            printf 'init (unspecified)\n'
            ;;
        *)
            printf 'unknown\n'
            ;;
    esac

    return "$EXIT_SUCCESS"
}

# Populate system information.
system_detect() {
    local os_file="${1:-/etc/os-release}"

    if [[ $# -eq 0 && ! -r "$os_file" ]]; then
        os_file="/usr/lib/os-release"
    fi

    log_debug "Detecting system information."

    SYS_OS_ID="$(system_os_field "$os_file" ID)" ||
        SYS_OS_ID="unknown"

    SYS_OS_NAME="$(system_os_field "$os_file" PRETTY_NAME)" ||
        SYS_OS_NAME="unknown"

    SYS_OS_VERSION="$(system_os_field "$os_file" VERSION_ID)" ||
        SYS_OS_VERSION="unknown"

    SYS_ARCH="$(uname -m 2> /dev/null)" ||
        SYS_ARCH="unknown"

    SYS_KERNEL="$(uname -r 2> /dev/null)" ||
        SYS_KERNEL="unknown"

    SYS_HOSTNAME="$(uname -n 2> /dev/null)" ||
        SYS_HOSTNAME="unknown"

    SYS_PACKAGE_MANAGER="$(
        system_detect_package_manager "$SYS_OS_ID"
    )"

    SYS_INIT="$(system_detect_init)"

    log_debug "Distrubution: $SYS_OS_NAME"
    log_debug "Architecture: $SYS_ARCH"
    log_debug "Package manager: $SYS_PACKAGE_MANAGER"
    log_debug "Init system: $SYS_INIT"

    return "$EXIT_SUCCESS"
}

# Check whether the distribution is an initial development target.
system_is_supported() {
    is_linux || return "$EXIT_UNSUPPORTED_SYSTEM"

    case "$SYS_OS_ID" in
        debian | ubuntu)
            [[ "$SYS_PACKAGE_MANAGER" == "apt" ]] ||
                return "$EXIT_UNSUPPORTED_SYSTEM"
            ;;

        *)
            return "$EXIT_UNSUPPORTED_SYSTEM"
            ;;
    esac

    return "$EXIT_SUCCESS"
}

# Return current privilege level.
system_privilege_level() {
    if is_root; then
        printf 'Root\n'
    else
        printf 'Unprivileged\n'
    fi
}

# Print a compact system summary.
system_print_info() {
    printf '  %-18s %s\n' \
        "Operating system" "$SYS_OS_NAME" \
        "Architecture" "$SYS_ARCH" \
        "Package manager" "$SYS_PACKAGE_MANAGER" \
        "Init system" "$SYS_INIT" \
        "Privileges" "$(system_privilege_level)"
}

# Print detailed system information.
system_print_details() {
    system_print_info

    printf '  %-18s %s\n' \
        "Distribution ID" "$SYS_OS_ID" \
        "OS version" "$SYS_OS_VERSION" \
        "Kernel" "$SYS_KERNEL" \
        "Hostname" "$SYS_HOSTNAME"
}
