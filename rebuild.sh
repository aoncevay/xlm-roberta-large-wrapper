#!/bin/sh
# Joins the split files back into the originals and checks their SHA-256.
# Usage: sh rebuild.sh
set -eu
cd "$(dirname "$0")"
if command -v sha256sum >/dev/null 2>&1; then sha() { sha256sum "$1"; }; else sha() { shasum -a 256 "$1"; }; fi
[ $# -gt 0 ] || set -- model.safetensors
for f in "$@"; do
  if [ -f "$f" ]; then echo "$f: already rebuilt"; continue; fi
  [ -d "$f" ] || { echo "$f: pieces not found" >&2; exit 1; }
  want=$(awk -v f="$f" '$2 == f {print $1}' SHA256SUMS)
  cat "$f"/part_* > "$f.rebuild"
  got=$(sha "$f.rebuild" | cut -d' ' -f1)
  if [ -z "$want" ] || [ "$got" != "$want" ]; then
    rm -f "$f.rebuild"; echo "$f: checksum mismatch" >&2; exit 1
  fi
  mv "$f" "$f.parts"      # the pieces folder has the same name as the file
  mv "$f.rebuild" "$f"
  echo "$f: OK (pieces moved to $f.parts, safe to delete)"
done
