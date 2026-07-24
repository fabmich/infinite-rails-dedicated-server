#!/bin/sh
set -eu

SRC="/Worlds"
DEST="/backups"
MAX_COPIES="${MAX_COPIES:-12}"

timestamp="$(date +%Y-%m-%d_%H-%M-%S)"
target="${DEST}/infinite-rails-worlds_${timestamp}"

mkdir -p "$DEST"

if [ ! -d "$SRC" ]; then
  echo "[backup] source not found: $SRC" >&2
  exit 1
fi

if ! find "$SRC" -mindepth 1 -print -quit | grep -q .; then
  echo "[backup] source is empty, skipping"
  exit 0
fi

mkdir -p "$target"
cp -a "$SRC"/. "$target"/
echo "[backup] created $target"

cd "$DEST"

old_items="$(ls -1 | grep '^infinite-rails-worlds_' | sort -r | tail -n +$((MAX_COPIES + 1)) || true)"

if [ -n "$old_items" ]; then
  echo "[backup] deleting old backups:"
  echo "$old_items"
  echo "$old_items" | xargs -r rm -rf
fi
