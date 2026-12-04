#!/bin/sh
# Fetch the pinned Libretro controller profiles for the Android build.
set -eu

UPSTREAM_URL="https://github.com/libretro/retroarch-joypad-autoconfig.git"
UPSTREAM_SHA="0a675f2e98bd43d2eff088a2dd580797d3a8e89f"
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/.." && pwd)
ASSETS_DIR="$REPO_ROOT/app/src/main/assets/autoconfig/android"
TMP_DIR=$(mktemp -d -t rajc.XXXXXX)
trap 'rm -rf "$TMP_DIR"' EXIT

echo "Fetching Libretro controller profiles at $UPSTREAM_SHA..."
git -C "$TMP_DIR" init --quiet
git -C "$TMP_DIR" fetch --no-tags --depth=1 "$UPSTREAM_URL" "$UPSTREAM_SHA"
git -C "$TMP_DIR" checkout --quiet --detach FETCH_HEAD
test "$(git -C "$TMP_DIR" rev-parse HEAD)" = "$UPSTREAM_SHA"

set -- "$TMP_DIR"/android/*.cfg
if [ ! -f "$1" ]; then
    echo "No Android controller profiles found at $UPSTREAM_SHA" >&2
    exit 1
fi

mkdir -p "$ASSETS_DIR"
cp "$@" "$ASSETS_DIR/"
echo "Installed $# Android controller profiles from $UPSTREAM_SHA"
