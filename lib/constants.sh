#!/usr/bin/env bash
# shellcheck disable=SC2034

# Prevent this library from being loaded multiple times
if [[ "${BASIC_SETUP_CONSTANTS_LOADED:-false}" == "true" ]]; then
    return 0
fi

readonly BASIC_SETUP_CONSTANTS_LOADED=true

# Project metadata
readonly APP_NAME="basic-setup"
readonly APP_DESCRIPTION="Linux server provisioning and hardening tool"
readonly APP_REPOSITORY="https://github.com/KingIronMan2011/basic-setup"
readonly APP_LICENSE="MIT"

# Minimum supported Bash version
readonly APP_MIN_BASH_MAJOR=4
readonly APP_MIN_BASH_MINOR=4

# System paths
readonly APP_CONFIG_DIR="/etc/basic-setup"
readonly APP_DATA_DIR="/var/lib/basic-setup"
readonly APP_LOG_DIR="/var/log/basic-setup"
readonly APP_BACKUP_DIR="/var/lib/basic-setup/backups"

# Exit codes
readonly EXIT_SUCCESS=0
readonly EXIT_FAILURE=1
readonly EXIT_INVALID_ARGUMENTS=2
readonly EXIT_UNSUPPORTED_SYSTEM=3
readonly EXIT_PERMISSION_DENIED=4
readonly EXIT_MISSING_DEPENDENCY=5
readonly EXIT_CONFIGURATION_ERROR=6
readonly EXIT_OPERATION_CANCELED=130
