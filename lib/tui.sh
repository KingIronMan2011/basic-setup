#!/usr/bin/env bash

if [[ "${BASIC_SETUP_TUI_LOADED:-false}" == "true" ]]; then
    return 0
fi

readonly BASIC_SETUP_TUI_LOADED=true

# Determine whether the terminal supports the interactive interface.
tui_can_render() {
    is_interactive &&
        [[ "${TERM:-dumb}" != "dumb" ]]
}

# Determine whether colored output is appropriate.
tui_color_enabled() {
    [[ -t 1 ]] &&
        [[ "${TERM:-dumb}" != "dumb" ]] &&
        [[ -z "${NO_COLOR:-}" ]]
}

# Apply an ANSI text style.
tui_style() {
    local style="$1"

    if tui_color_enabled; then
        printf '\033[%sm' "$style"
    fi
}

# Reset the current text style.
tui_reset() {
    tui_style 0
}

# Clear the visible terminal screen.
tui_clear() {
    if tui_can_render; then
        printf '\033[H\033[2J'
    fi
}

# Print a horizontal seperator.
tui_seperator() {
    tui_style 90

    printf '  %s\n' \
        '------------------------------------------'

    tui_reset
}

# Read and normalize a keyboard input.
tui_read_key() {
    local -n _key_result="$1"

    local first=""
    local second=""
    local third=""

    if ! IFS= read -rsn1 first; then
        return "$EXIT_OPERATION_CANCELED"
    fi

    case "$first" in
        $'\033')
            if ! IFS= read -rsn1 -t 0.15 second; then
                _key_result="escape"
                return "$EXIT_SUCCESS"
            fi

            if [[ "$second" != "[" && "$second" != "O" ]]; then
                _key_result="unknown"
                return "$EXIT_SUCCESS"
            fi

            if ! IFS= read -rsn1 -t 0.15 third; then
                _key_result="unknown"
                return "$EXIT_SUCCESS"
            fi

            case "$third" in
                A)
                    _key_result="up"
                    ;;
                B)
                    _key_result="down"
                    ;;
                C)
                    _key_result="right"
                    ;;
                D)
                    _key_result="left"
                    ;;
                H)
                    _key_result="home"
                    ;;
                F)
                    _key_result="end"
                    ;;
                *)
                    _key_result="unknown"
                    ;;
            esac
            ;;
        "")
            _key_result="enter"
            ;;
        " ")
            _key_result="space"
            ;;
        q | Q | $'\004')
            _key_result="quit"
            ;;
        *)
            _key_result="unknown"
            ;;
    esac

    return "$EXIT_SUCCESS"
}

# Calculate the next cursor position.
tui_move_index() {
    local current="$1"
    local count="$2"
    local direction="$3"

    ((count > 0)) || return "$EXIT_INVALID_ARGUMENTS"

    case "$direction" in
        up)
            printf '%d\n' "$(((current + count - 1) % count))"
            ;;
        down)
            printf '%d\n' "$(((current + 1) % count))"
            ;;
        home)
            printf '0\n'
            ;;
        end)
            printf '%d\n' "$((count - 1))"
            ;;
        *)
            printf '%d\n' "$current"
            ;;
    esac
}

# Display an interactive single-select or multi-select menu.
#
# Arguments:
#   1. Name of the output array
#   2. Selection mode: single or multi
#   3. Menu title
#   4. Optional header function
#   5+. Menu options
#
# Returns selected option indexes through the output array.
tui_menu() {
    [[ $# -ge 5 ]] || return "$EXIT_INVALID_ARGUMENTS"

    local -n _menu_result="$1"
    local mode="$2"
    local title="$3"
    local header="$4"

    shift 4

    local -a options=("$@")
    local -a checked=()

    local count="${#options[@]}"
    local cursor=0
    local index
    local key=""
    local marker
    local checkbox

    _menu_result=()

    case "$mode" in
        single | multi) ;;
        *)
            return "$EXIT_INVALID_ARGUMENTS"
            ;;
    esac

    if ! tui_can_render; then
        log_error "An interactive terminal is required."

        return "$EXIT_INVALID_ARGUMENTS"
    fi

    for ((index = 0; index < count; index++)); do
        checked[index]=0
    done

    while true; do
        tui_clear

        if [[ -n "$header" ]]; then
            "$header"
        fi

        tui_style 1
        printf '\n  %s\n\n' "$title"
        tui_reset

        for ((index = 0; index < count; index++)); do
            marker=" "

            if ((index == cursor)); then
                marker=">"
                tui_style '1;32'
            fi

            if [[ "$mode" == "multi" ]]; then
                checkbox="[ ]"

                if ((checked[index] == 1)); then
                    checkbox="[x]"
                fi

                printf '  %s %s %s\n' \
                    "$marker" \
                    "$checkbox" \
                    "${options[index]}"
            else
                printf '  %s %s\n' \
                    "$marker" \
                    "${options[index]}"
            fi
            tui_reset
        done

        printf '\n'

        tui_style 90

        if [[ "$mode" == "multi" ]]; then
            printf '  Up/Down: Navigate | Space: Toggle | Enter: Confirm | Q: Cancel\n'
        else
            printf '  Up/Down: Navigate | Enter: Select | Q: Cancel\n'
        fi

        tui_reset

        tui_read_key key || return "$EXIT_OPERATION_CANCELED"

        case "$key" in
            up | down | home | end)
                cursor="$(
                    tui_move_index "$cursor" "$count" "$key"
                )"
                ;;

            space)
                if [[ "$mode" == "multi" ]]; then
                    checked[cursor]=$((1 - checked[cursor]))
                fi
                ;;

            enter)
                if [[ "$mode" == "single" ]]; then
                    _menu_result=("$cursor")
                else
                    for ((index = 0; index < count; index++)); do
                        if ((checked[index] == 1)); then
                            _menu_result+=("$index")
                        fi
                    done
                fi

                return "$EXIT_SUCCESS"
                ;;

            escape | quit)
                return "$EXIT_OPERATION_CANCELED"
                ;;
        esac
    done
}

# Display a single-selection menu.
tui_select() {
    [[ $# -ge 4 ]] || return "$EXIT_INVALID_ARGUMENTS"

    tui_menu "$1" single "${@:2}"
}

# Display a multi-selection menu.
tui_multiselect() {
    [[ $# -ge 4 ]] || return "$EXIT_INVALID_ARGUMENTS"

    tui_menu "$1" multi "${@:2}"
}

# Prompt for a text value with an optional default.
tui_prompt() {
    local -n _prompt_result="$1"

    local _prompt_question="$2"
    local _prompt_default="${3:-}"
    local _prompt_response=""

    if [[ -n "$_prompt_default" ]]; then
        printf '  %s [%s]: ' \
            "$_prompt_question" "$_prompt_default"
    else
        printf '  %s: ' "$_prompt_question"
    fi

    if ! IFS= read -r _prompt_response; then
        return "$EXIT_OPERATION_CANCELED"
    fi

    _prompt_result="${_prompt_response:-$_prompt_default}"

    return "$EXIT_SUCCESS"
}

# Display a yes/no confirmation prompt.
tui_confirm() {
    local question="$1"
    local default="${2:-n}"
    local response=""
    local indicator

    case "$default" in
        y)
            indicator="Y/n"
            ;;
        n)
            indicator="y/N"
            ;;
        *)
            return "$EXIT_INVALID_ARGUMENTS"
            ;;
    esac

    while true; do
        printf '  %s [%s]: ' "$question" "$indicator"

        if ! IFS= read -r response; then
            return "$EXIT_OPERATION_CANCELED"
        fi

        # Use the configured default when Enter is pressed.
        if [[ -z "$response" ]]; then
            response="$default"
        fi

        case "${response,,}" in
            y | yes)
                return "$EXIT_SUCCESS"
                ;;
            n | no)
                return "$EXIT_FAILURE"
                ;;
            *)
                printf '  Please enter yes or no.\n'
                ;;
        esac
    done
}

# Pause until the user presses Enter.
tui_pause() {
    printf '\n  Press Enter to continue...'

    IFS= read -r ||
        return "$EXIT_OPERATION_CANCELED"

    return "$EXIT_SUCCESS"
}
