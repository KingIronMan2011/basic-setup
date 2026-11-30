#!/usr/bin/env bash

set -Eeuo pipefail

PROJECT_ROOT="$(
    cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." &&
        pwd -P
)"

cd "$PROJECT_ROOT"

if ! command -v shellcheck > /dev/null 2>&1; then
    printf 'Error: ShellCheck is not installed.\n' >&2

    exit 1
fi

printf 'Running Bash syntax checks...\n'

find . \
    -type d -name '.git' -prune -o \
    -type f -name '*.sh' -print0 |
    while IFS= read -r -d '' file; do
        bash -n "$file"
    done

printf 'Running ShellCheck...\n'

find . \
    -type d -name '.git' -prune -o \
    -type f -name '*.sh' -print0 |
    sort -z |
    xargs -0 -r shellcheck

printf 'All lint checks passed.\n'
