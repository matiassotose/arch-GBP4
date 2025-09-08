#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INCLUDE_FILE="$ROOT/dotfiles.include"
DEST="$ROOT/dotfiles"

# Resolve a host tag without depending strictly on `hostname` binary
HOSTTAG="$(
  { command -v hostname >/dev/null 2>&1 && hostname -s; } \
  || { command -v hostnamectl >/dev/null 2>&1 && hostnamectl --static; } \
  || uname -n \
  || echo unknown-host
)"

# Hard dependency check
if ! command -v rsync >/dev/null 2>&1; then
  echo "ERROR: rsync is required. Install with: sudo pacman -S rsync" >&2
  exit 1
fi

if [[ ! -f "$INCLUDE_FILE" ]]; then
  cat >&2 <<EOF
ERROR: $INCLUDE_FILE not found.
Create it with HOME-relative paths, one per line. Example:

  .config/hypr/
  .config/waybar/
  .config/wofi/
  .config/kitty/
  .zshrc
  .gitconfig

EOF
  exit 1
fi

mkdir -p "$DEST"

echo "[dotfiles] Snapshot from \$HOME to repo ($DEST)"
while IFS= read -r RELPATH; do
  # Skip empty lines/comments
  [[ -z "${RELPATH// }" || "$RELPATH" =~ ^\s*# ]] && continue

  SRC="$HOME/$RELPATH"
  DST="$DEST/$RELPATH"

  if [[ -e "$SRC" ]]; then
    echo "  • copying: ~/$RELPATH"
    mkdir -p "$(dirname "$DST")"
    rsync -a --delete "$SRC" "$DST"
  else
    echo "  • skip (not found): ~/$RELPATH"
  fi
done < "$INCLUDE_FILE"

echo "$HOSTTAG" > "$DEST/.last_snapshot_host"
echo "✔ Snapshot complete. Review and commit."

