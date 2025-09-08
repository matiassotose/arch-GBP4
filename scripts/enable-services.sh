#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

enable_units() {
  local mode="$1" file="$2" type="$3"  # type: service|timer
  [ -f "$file" ] || return 0

  echo "[*] Enabling ${mode} ${type}s from ${file}..."

  # Enable (from "... enabled" sections)
  awk "/# ${mode}: enabled ${type}s/{flag=1;next}/^# /{flag=0}flag" "$file" \
  | awk '{print $1,$2}' \
  | while read -r unit state; do
      [ -n "${unit:-}" ] || continue
      [ "$state" = "enabled" ] || continue
      if [ "$mode" = "system" ]; then
        sudo systemctl enable --now "$unit" || true
      else
        systemctl --user enable --now "$unit" || true
      fi
    done

  # Start (from "... running" sections)
  awk "/# ${mode}: running ${type}s/{flag=1;next}/^# /{flag=0}flag" "$file" \
  | awk '{print $1}' \
  | while read -r unit; do
      [ -n "${unit:-}" ] || continue
      if [ "$mode" = "system" ]; then
        sudo systemctl start "$unit" || true
      else
        systemctl --user start "$unit" || true
      fi
    done
}

enable_units system "$ROOT/services/system.txt" service
enable_units system "$ROOT/services/system.txt" timer
enable_units user   "$ROOT/services/user.txt"   service
enable_units user   "$ROOT/services/user.txt"   timer

echo "✔ Services restored according to snapshots."

