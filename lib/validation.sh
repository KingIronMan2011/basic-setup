#!/usr/bin/env bash

if [[ "${BASIC_SETUP_VALIDATION_LOADED:-false}" == "true" ]]; then
    return 0
fi

readonly BASIC_SETUP_VALIDATION_LOADED=true

# Validate a conservative Linux username.
validate_username() {
    local username="${1:-}"

    [[ ${#username} -le 32 ]] || return 1
    [[ "$username" =~ ^[a-z_][a-z0-9_-]*$ ]] || return 1
    [[ "$username" != "root" ]]
}

# Validate a single hostname label.
validate_hostname() {
    local hostname="${1:-}"

    [[ ${#hostname} -le 63 ]] || return 1
    [[ "$hostname" =~ ^[a-zA-Z0-9]([a-zA-Z0-9-]*[a-zA-Z0-9])?$ ]]
}

# Validate a TCP or UDP port number.
validate_port() {
    local port="${1:-}"

    [[ "$port" =~ ^[0-9]{1,5}$ ]] || return 1

    ((10#$port >= 1 && 10#$port <= 65535))
}

# Validate a plain Debian package name.
validate_package_name() {
    local package="${1:-}"

    [[ "$package" =~ ^[a-z0-9][a-z0-9.+-]*$ ]] || return 1

    # APT interprets trailing plus and minus characters specially.
    [[ "$package" != *+ && "$package" != *- ]]
}

# Validate the basic syntax of a timezone identifier.
validate_timezone() {
    local timezone="${1:-}"

    [[ "$timezone" =~ ^[a-zA-Z0-9_+-]+(/[a-zA-Z0-9_+-]+)*$ ]]
}

# Validate the basic syntax of a local identifier.
validate_locale() {
    local locale="${1:-}"

    [[ "$locale" =~ ^[a-zA-Z0-9][a-zA-Z0-9_.@-]*$ ]]
}
