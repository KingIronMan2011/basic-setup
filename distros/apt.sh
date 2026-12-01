#!/usr/bin/env bash

if [[ "${BASIC_SETUP_APT_LOADED:-false}" == "true" ]]; then
    return 0
fi

readonly BASIC_SETUP_APT_LOADED=true

# Refresh package repository metadata.
apt_refresh() {
    apt -o APT::Update::Error-Mode=any update
}

# Upgrade installed packages without permitting removals.
apt_upgrade() {
    apt --no-remove -y upgrade
}

# Install the requested packages without permitting removals.
apt_install() {
    [[ $# -gt 0 ]] || return "$EXIT_INVALID_ARGUMENTS"

    apt --no-remove -y install "$@"
}

# Check whether a package is installed.
apt_is_installed() {
    local package="$1"
    local status

    status="$(
        dpkg-query -W -f='${Status}' "$package" 2>/dev/null
    )" || return "$EXIT_FAILURE"

    [[ "$status" == "install ok installed" ]]
}
