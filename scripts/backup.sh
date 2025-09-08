#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "[1/4] Exporting package lists..."
mkdir -p "$ROOT/pkg"
pacman -Qqen > "$ROOT/pkg/pacman-explicit.txt"   # Explicit packages from official repos
pacman -Qqem > "$ROOT/pkg/aur.txt"               # Foreign/AUR packages (installed via yay)

echo "[2/4] Capturing system services and timers..."
mkdir -p "$ROOT/services"
{
  echo "# system: enabled services"
  systemctl list-unit-files --type=service --state=enabled | awk 'NR>1{print $1,$2}'
  echo
  echo "# system: running services"
  systemctl list-units --type=service --state=running | awk 'NR>1{print $1}'
  echo
  echo "# system: enabled timers"
  systemctl list-unit-files --type=timer --state=enabled | awk 'NR>1{print $1,$2}'
  echo
  echo "# system: running timers"
  systemctl list-units --type=timer --state=running | awk 'NR>1{print $1}'
} > "$ROOT/services/system.txt"

echo "[3/4] Capturing user services and timers..."
{
  echo "# user: enabled services"
  systemctl --user list-unit-files --type=service --state=enabled | awk 'NR>1{print $1,$2}'
  echo
  echo "# user: running services"
  systemctl --user list-units --type=service --state=running | awk 'NR>1{print $1}'
  echo
  echo "# user: enabled timers"
  systemctl --user list-unit-files --type=timer --state=enabled | awk 'NR>1{print $1,$2}'
  echo
  echo "# user: running timers"
  systemctl --user list-units --type=timer --state=running | awk 'NR>1{print $1}'
} > "$ROOT/services/user.txt"

echo "[4/4] Backing up common /etc configs..."
mkdir -p "$ROOT/system"
sudo cp -f /etc/pacman.conf         "$ROOT/system/pacman.conf"      || true
sudo cp -f /etc/pacman.d/mirrorlist "$ROOT/system/mirrorlist"        || true
sudo cp -f /etc/mkinitcpio.conf     "$ROOT/system/mkinitcpio.conf"   || true
sudo cp -f /etc/locale.gen          "$ROOT/system/locale.gen"        || true
sudo cp -f /etc/locale.conf         "$ROOT/system/locale.conf"       || true
sudo cp -f /etc/vconsole.conf       "$ROOT/system/vconsole.conf"     || true
[ -f /etc/default/grub ] && sudo cp -f /etc/default/grub "$ROOT/system/grub.default" || true

echo "✔ Backup completed. Review changes, clean up secrets if needed, and commit."

