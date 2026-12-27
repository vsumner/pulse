#!/bin/sh
set -eu
cd "$(dirname "$0")"
BLOOD=${BLOOD:-blood}
case "$("$BLOOD" --version)" in
  "blood 0.0.23 "*) ;;
  *) echo "Pulse requires pinned Blood 0.0.23" >&2; exit 1 ;;
esac
mkdir -p build
BLOOD_CACHE_DIR=$(mktemp -d "${TMPDIR:-/tmp}/pulse-blood.XXXXXX")
export BLOOD_CACHE_DIR BLOOD_OFFLINE=1
trap 'rm -rf "$BLOOD_CACHE_DIR"' EXIT
"$BLOOD" load --stage-only .
"$BLOOD" check src
"$BLOOD" test --engine vm src
"$BLOOD" build pulsecore --release --emit staticlib --emit-header build/pulse.h -o build/libpulse.a
clang -fobjc-arc -Wall -Wextra -Werror -I build macos/main.m build/libpulse.a -framework AppKit -o build/Pulse
mkdir -p build/Pulse.app/Contents/MacOS
cp build/Pulse build/Pulse.app/Contents/MacOS/Pulse
cp macos/Info.plist build/Pulse.app/Contents/Info.plist
codesign --force --sign - build/Pulse.app
codesign --verify build/Pulse.app
