#!/bin/sh
set -eu

blocked_files=$(git ls-files --cached --ignored --exclude-standard)
if [ -n "$blocked_files" ]; then
    printf '%s\n' 'Tracked files match the private-file ignore rules:' >&2
    printf '%s\n' "$blocked_files" >&2
    exit 1
fi
