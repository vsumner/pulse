#!/bin/sh
set -eu
cd "$(dirname "$0")"
test -x build/Pulse
root=$(mktemp -d "${TMPDIR:-/tmp}/pulse-check.XXXXXX")
trap 'rm -rf "$root"' EXIT
git -C "$root" init -q repo
git -C "$root/repo" -c user.name=Fixture -c user.email=fixture@example.invalid commit --allow-empty -qm initial
test "$(./build/Pulse --check "$root/repo")" = 1
git -C "$root/repo" worktree add -qb test "$root/another checkout"
test "$(./build/Pulse --check "$root/repo")" = 2
test "$(./build/Pulse --check "$root/another checkout")" = 2
newline=$(printf 'name\nwith newline')
git -C "$root/repo" worktree add -qb newline "$root/$newline"
test "$(./build/Pulse --check "$root/repo")" = 3
if ./build/Pulse --check "$root" >/dev/null 2>&1; then
    echo "non-repository unexpectedly produced a valid observation" >&2
    exit 1
fi
printf '%s\n' "Pulse native CLI: all five repository observations passed."
