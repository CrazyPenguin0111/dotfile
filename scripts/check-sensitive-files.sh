#!/bin/sh
set -eu

python3 - "$@" <<'PY'
import os
from pathlib import Path
import subprocess
import sys
import tempfile

repository_root = subprocess.check_output([
    "git", "rev-parse", "--show-toplevel",
]).decode().strip()
os.chdir(repository_root)
indexed_paths = set(subprocess.check_output([
    "git", "ls-files", "--cached", "-z",
]).split(b"\0"))
indexed_paths.discard(b"")

if sys.argv[1:] == ["--history"]:
    paths = set()
    commits = subprocess.check_output(["git", "rev-list", "--all"]).splitlines()
    for commit in commits:
        paths.update(subprocess.check_output([
            "git", "ls-tree", "-r", "--name-only", "-z", commit.decode(),
        ]).split(b"\0"))
    paths.discard(b"")
elif not sys.argv[1:]:
    paths = indexed_paths
else:
    sys.exit("Usage: check-sensitive-files.sh [--history]")

if not paths:
    sys.exit(0)

policy_environment = {
    key: value for key, value in os.environ.items() if not key.startswith("GIT_")
}
policy_environment["GIT_CONFIG_GLOBAL"] = os.devnull
policy_environment["GIT_CONFIG_SYSTEM"] = os.devnull
with tempfile.TemporaryDirectory(prefix="dotfiles-policy-") as directory:
    policy_root = Path(directory)
    subprocess.run(
        ["git", "-c", "init.templateDir=", "init", "--quiet", directory],
        env=policy_environment,
        check=True,
    )
    for filename in indexed_paths:
        if filename.rsplit(b"/", 1)[-1] != b".gitignore":
            continue
        destination = policy_root / os.fsdecode(filename)
        destination.parent.mkdir(parents=True, exist_ok=True)
        destination.write_bytes(subprocess.check_output([
            "git", "show", ":" + os.fsdecode(filename),
        ]))
    result = subprocess.run(
        ["git", "check-ignore", "--no-index", "--stdin", "-z"],
        input=b"\0".join(sorted(paths)) + b"\0",
        stdout=subprocess.PIPE,
        cwd=policy_root,
        env=policy_environment,
        check=False,
    )
    if result.returncode not in (0, 1):
        sys.exit(result.returncode)
    blocked_files = result.stdout.split(b"\0")

blocked_files = [path for path in blocked_files if path]
if blocked_files:
    print("Tracked files match the private-file ignore rules:", file=sys.stderr)
    for path in blocked_files[:20]:
        print(repr(path.decode(errors="replace")), file=sys.stderr)
    if len(blocked_files) > 20:
        print(f"... and {len(blocked_files) - 20} more files", file=sys.stderr)
    sys.exit(1)
PY
