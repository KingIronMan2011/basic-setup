#!/usr/bin/env bash

set -Eeuo pipefail

PROJECT_ROOT="$(
    cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." &&
        pwd -P
)"

cd "$PROJECT_ROOT"

if ! command -v shfmt > /dev/null 2>&1; then
    printf 'Error: shfmt is not installed.\n' >&2

    exit 1
fi

mode="${1:---write}"

case "$mode" in
    --write)
        printf 'Formatting Bash scripts...\n'

        shfmt -i 4 -ci -sr -w .
        ;;

    --check)
        printf 'Checking Bash script formatting...\n'

        shfmt -i 4 -ci -sr -d .
        ;;

    *)
        printf 'Usage: %s [--write|--check]\n' "$0" >&2

        exit 2
        ;;
esac

printf 'Formatting operation completed successfully.\n'
