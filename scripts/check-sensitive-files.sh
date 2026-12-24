#!/bin/sh
set -eu

python3 - "$@" <<'PY'
import subprocess
import sys

if sys.argv[1:] == ["--history"]:
    paths = set()
    commits = subprocess.check_output(["git", "rev-list", "--all"]).splitlines()
    for commit in commits:
        paths.update(subprocess.check_output([
            "git", "ls-tree", "-r", "--name-only", "-z", commit.decode(),
        ]).split(b"\0"))
    paths.discard(b"")
    result = subprocess.run(
        ["git", "check-ignore", "--no-index", "--stdin", "-z"],
        input=b"\0".join(sorted(paths)) + b"\0",
        stdout=subprocess.PIPE,
        check=False,
    )
    if result.returncode not in (0, 1):
        sys.exit(result.returncode)
    blocked_files = result.stdout.split(b"\0")
elif not sys.argv[1:]:
    blocked_files = subprocess.check_output([
        "git", "ls-files", "--cached", "--ignored", "--exclude-standard", "-z",
    ]).split(b"\0")
else:
    sys.exit("Usage: check-sensitive-files.sh [--history]")

blocked_files = [path for path in blocked_files if path]
if blocked_files:
    print("Tracked files match the private-file ignore rules:", file=sys.stderr)
    for path in blocked_files:
        print(repr(path.decode(errors="replace")), file=sys.stderr)
    sys.exit(1)
PY
