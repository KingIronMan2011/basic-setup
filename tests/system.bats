#!/usr/bin/env bats

setup() {
    APP_ROOT="$(
        cd -- "${BATS_TEST_DIRNAME}/.." &&
            pwd -P
    )"

    TEST_TMPDIR="$(mktemp -d)" || return 1

    source "${APP_ROOT}/lib/constants.sh"
    source "${APP_ROOT}/lib/core.sh"
    source "${APP_ROOT}/lib/logging.sh"
    source "${APP_ROOT}/lib/system.sh"

    cat > "${TEST_TMPDIR}/os-release" << 'EOF'
NAME="Debian GNU/Linux"
VERSION_ID="13"
PRETTY_NAME="Debian GNU/Linux 13"
ID=debian
EOF
}

teardown() {
    if [[ -n "${TEST_TMPDIR:-}" && -d "$TEST_TMPDIR" ]]; then
        rm -rf -- "$TEST_TMPDIR"
    fi
}

@test "os-release parser reads unquoted values" {
    run system_os_field "${TEST_TMPDIR}/os-release" ID

    [ "$status" -eq 0 ]
    [ "$output" = "debian" ]
}

@test "os-release parser reads double-quoted values" {
    run system_os_field "${TEST_TMPDIR}/os-release" PRETTY_NAME

    [ "$status" -eq 0 ]
    [ "$output" = "Debian GNU/Linux 13" ]
}

@test "os-release parser reads single-quoted values" {
    printf "ID='ubuntu'\n" > "${TEST_TMPDIR}/os-release"

    run system_os_field "${TEST_TMPDIR}/os-release" ID

    [ "$status" -eq 0 ]
    [ "$output" = "ubuntu" ]
}

@test "os-release parser rejects missing fields" {
    run system_os_field "${TEST_TMPDIR}/os-release" MISSING

    [ "$status" -eq 1 ]
}

@test "os-release parser handles missing files" {
    run system_os_field "${TEST_TMPDIR}/missing" ID

    [ "$status" -eq 1 ]
}

@test "os-release parser handles files without trailing newline" {
    printf 'ID=debian' > "${TEST_TMPDIR}/os-release"

    run system_os_field "${TEST_TMPDIR}/os-release" ID

    [ "$status" -eq 0 ]
    [ "$output" = "debian" ]
}

@test "os-release parser does not execute embedded commands" {
    local marker="${TEST_TMPDIR}/executed"

    printf 'ID="$(touch %s)"\n' "$marker" \
        > "${TEST_TMPDIR}/os-release"

    run system_os_field "${TEST_TMPDIR}/os-release" ID

    [ "$status" -eq 0 ]
    [[ "$output" == "\$(touch ${marker})" ]]
    [ ! -e "$marker" ]
}

@test "Debian package manager is detected" {
    command_exists() {
        [[ "$1" == "apt-get" ]]
    }

    run system_detect_package_manager debian

    [ "$status" -eq 0 ]
    [ "$output" = "apt" ]
}

@test "Ubuntu package manager is detected" {
    command_exists() {
        [[ "$1" == "apt-get" ]]
    }

    run system_detect_package_manager ubuntu

    [ "$status" -eq 0 ]
    [ "$output" = "apt" ]
}

@test "missing package manager is handled" {
    command_exists() {
        return 1
    }

    run system_detect_package_manager debian

    [ "$status" -eq 0 ]
    [ "$output" = "unknown" ]
}

@test "unknown distribution returns unknown package manager" {
    run system_detect_package_manager nonexistent

    [ "$status" -eq 0 ]
    [ "$output" = "unknown" ]
}

@test "systemd init process is detected" {
    printf 'systemd\n' > "${TEST_TMPDIR}/init"

    run system_detect_init "${TEST_TMPDIR}/init"

    [ "$status" -eq 0 ]
    [ "$output" = "systemd" ]
}

@test "OpenRC init process is detected" {
    printf 'openrc-init\n' > "${TEST_TMPDIR}/init"

    run system_detect_init "${TEST_TMPDIR}/init"

    [ "$status" -eq 0 ]
    [ "$output" = "openrc" ]
}

@test "missing init process information is handled" {
    run system_detect_init "${TEST_TMPDIR}/missing"

    [ "$status" -eq 0 ]
    [ "$output" = "unknown" ]
}

@test "Debian with APT is an initial supported target" {
    SYS_OS_ID="debian"
    SYS_PACKAGE_MANAGER="apt"

    run system_is_supported

    [ "$status" -eq 0 ]
}

@test "Ubuntu with APT is an initial supported target" {
    SYS_OS_ID="ubuntu"
    SYS_PACKAGE_MANAGER="apt"

    run system_is_supported

    [ "$status" -eq 0 ]
}

@test "unsupported distributions are rejected" {
    SYS_OS_ID="arch"
    SYS_PACKAGE_MANAGER="pacman"

    run system_is_supported

    [ "$status" -eq 3 ]
}

@test "supported distributions require their package manager" {
    SYS_OS_ID="debian"
    SYS_PACKAGE_MANAGER="unknown"

    run system_is_supported

    [ "$status" -eq 3 ]
}

@test "system detection populates OS properties" {
    system_detect "${TEST_TMPDIR}/os-release"

    [ "$SYS_OS_ID" = "debian" ]
    [ "$SYS_OS_NAME" = "Debian GNU/Linux 13" ]
    [ "$SYS_OS_VERSION" = "13" ]
    [ "$SYS_ARCH" != "unknown" ]
    [ "$SYS_KERNEL" != "unknown" ]
}

@test "detailed system information can be displayed" {
    system_detect "${TEST_TMPDIR}/os-release"

    run system_print_details

    [ "$status" -eq 0 ]
    [[ "$output" == *"Debian GNU/Linux 13"* ]]
    [[ "$output" == *"Architecture"* ]]
    [[ "$output" == *"Hostname"* ]]
}
