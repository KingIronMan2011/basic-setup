#!/usr/bin/env bats

setup() {
    APP_ROOT="$(
        cd -- "${BATS_TEST_DIRNAME}/.." &&
            pwd -P
    )"

    source "${APP_ROOT}/lib/constants.sh"
    source "${APP_ROOT}/lib/core.sh"
    source "${APP_ROOT}/lib/logging.sh"
    source "${APP_ROOT}/lib/tui.sh"
}

# Return a decoded key through stdout for testing.
read_key_for_test() {
    local result

    tui_read_key result || return "$?"

    printf '%s\n' "$result"
}

# Simulate an interactive terminal with predefined keyboard input.
mock_terminal() {
    MOCK_KEYS=("$@")
    MOCK_KEY_INDEX=0

    tui_can_render() {
        return 0
    }

    tui_clear() {
        return 0
    }

    tui_read_key() {
        local -n _mock_key_result="$1"

        if ((MOCK_KEY_INDEX >= ${#MOCK_KEYS[@]})); then
            return "$EXIT_OPERATION_CANCELED"
        fi

        _mock_key_result="${MOCK_KEYS[MOCK_KEY_INDEX]}"

        MOCK_KEY_INDEX=$((MOCK_KEY_INDEX + 1))
    }
}

@test "keyboard input recognizes the up arrow" {
    run read_key_for_test <<< $'\033[A'

    [ "$status" -eq 0 ]
    [ "$output" = "up" ]
}

@test "keyboard input recognizes the down arrow" {
    run read_key_for_test <<< $'\033[B'

    [ "$status" -eq 0 ]
    [ "$output" = "down" ]
}

@test "keyboard input recognizes Enter" {
    run read_key_for_test <<< ""

    [ "$status" -eq 0 ]
    [ "$output" = "enter" ]
}

@test "keyboard input recognizes Space" {
    run read_key_for_test <<< " "

    [ "$status" -eq 0 ]
    [ "$output" = "space" ]
}

@test "keyboard input recognizes the quit key" {
    run read_key_for_test <<< "q"

    [ "$status" -eq 0 ]
    [ "$output" = "quit" ]
}

@test "keyboard input handles unknown keys" {
    run read_key_for_test <<< "x"

    [ "$status" -eq 0 ]
    [ "$output" = "unknown" ]
}

@test "menu navigation moves upward" {
    run tui_move_index 2 5 up

    [ "$status" -eq 0 ]
    [ "$output" = "1" ]
}

@test "menu navigation moves downward" {
    run tui_move_index 2 5 down

    [ "$status" -eq 0 ]
    [ "$output" = "3" ]
}

@test "upward navigation wraps around" {
    run tui_move_index 0 5 up

    [ "$status" -eq 0 ]
    [ "$output" = "4" ]
}

@test "downward navigation wraps around" {
    run tui_move_index 4 5 down

    [ "$status" -eq 0 ]
    [ "$output" = "0" ]
}

@test "home navigation selects the first option" {
    run tui_move_index 3 5 home

    [ "$status" -eq 0 ]
    [ "$output" = "0" ]
}

@test "end navigation selects the last option" {
    run tui_move_index 0 5 end

    [ "$status" -eq 0 ]
    [ "$output" = "4" ]
}

@test "navigation rejects an empty menu" {
    run tui_move_index 0 0 down

    [ "$status" -eq 2 ]
}

@test "single-selection menu returns the selected index" {
    local -a selection=()

    mock_terminal down enter

    tui_select selection \
        "Select an option" \
        "" \
        "First" "Second" "Third" > /dev/null

    [ "${#selection[@]}" -eq 1 ]
    [ "${selection[0]}" -eq 1 ]
}

@test "multi-selection menu returns multiple indexes" {
    local -a selection=()

    mock_terminal space down down space enter

    tui_multiselect selection \
        "Select options" \
        "" \
        "First" "Second" "Third" > /dev/null

    [ "${#selection[@]}" -eq 2 ]
    [ "${selection[0]}" -eq 0 ]
    [ "${selection[1]}" -eq 2 ]
}

@test "multi-selection menu supports deselection" {
    local -a selection=()

    mock_terminal space space enter

    tui_multiselect selection \
        "Select options" \
        "" \
        "First" "Second" > /dev/null

    [ "${#selection[@]}" -eq 0 ]
}

@test "menu cancellation returns the correct exit code" {
    local -a selection=()

    mock_terminal quit

    run tui_select selection \
        "Select an option" \
        "" \
        "First" "Second"

    [ "$status" -eq 130 ]
}

@test "menu requires an interactive terminal" {
    local -a selection=()

    run tui_select selection \
        "Select an option" \
        "" \
        "First" "Second"

    [ "$status" -eq 2 ]
}

@test "text prompts return entered values" {
    local result=""

    tui_prompt result "Enter a hostname" \
        <<< "test-server" > /dev/null

    [ "$result" = "test-server" ]
}

@test "text prompts support default values" {
    local result=""

    tui_prompt result "Enter a hostname" "localhost" \
        <<< "" > /dev/null

    [ "$result" = "localhost" ]
}

@test "confirmation accepts yes" {
    run tui_confirm "Continue?" n <<< "yes"

    [ "$status" -eq 0 ]
}

@test "confirmation accepts no" {
    run tui_confirm "Continue?" y <<< "no"

    [ "$status" -eq 1 ]
}

@test "confirmation defaults to no" {
    run tui_confirm "Continue?" <<< ""

    [ "$status" -eq 1 ]
}

@test "confirmation supports a default of yes" {
    run tui_confirm "Continue?" y <<< ""

    [ "$status" -eq 0 ]
}

@test "confirmation handles invalid input" {
    run tui_confirm "Continue?" n <<< $'invalid\nyes'

    [ "$status" -eq 0 ]
    [[ "$output" == *"Please enter yes or no."* ]]
}

@test "confirmation rejects an invalid default" {
    run tui_confirm "Continue?" invalid

    [ "$status" -eq 2 ]
}
