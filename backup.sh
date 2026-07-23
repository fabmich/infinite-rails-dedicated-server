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

cd "$DEST"
ls -1dt infinite-rails-worlds_* 2>/dev/null | tail -n +$((MAX_COPIES + 1)) | xargs -r rm -rf

echo "[backup] created $target"
