#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

echo "[0] Installing base tools (git, base-devel, rsync, stow)..."
sudo pacman -Sy --needed --noconfirm git base-devel rsync stow

echo "[1] Restoring pacman.conf and mirrorlist (if present)..."
[ -f "$ROOT/system/pacman.conf" ]  && sudo cp -f "$ROOT/system/pacman.conf"  /etc/pacman.conf
[ -f "$ROOT/system/mirrorlist" ]   && sudo cp -f "$ROOT/system/mirrorlist"   /etc/pacman.d/mirrorlist
sudo pacman -Sy

echo "[2] Installing yay (if missing)..."
if ! command -v yay >/dev/null 2>&1; then
  tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
  git clone https://aur.archlinux.org/yay.git "$tmp/yay"
  pushd "$tmp/yay" >/dev/null
  makepkg -si --noconfirm
  popd >/dev/null
fi

echo "[3] Installing official repo packages..."
[ -f "$ROOT/pkg/pacman-explicit.txt" ] && sudo pacman -S --needed --noconfirm - < "$ROOT/pkg/pacman-explicit.txt" || true

echo "[4] Installing AUR packages with yay..."
[ -f "$ROOT/pkg/aur.txt" ] && yay -S --needed --noconfirm - < "$ROOT/pkg/aur.txt" || true

echo "[5] Restoring dotfiles with GNU Stow..."
if [ -d "$ROOT/dotfiles" ]; then
  pushd "$ROOT/dotfiles" >/dev/null
  for module in */ ; do
    stow -v -R "$module" -t "$HOME"
  done
  popd >/dev/null
fi

echo "[6] Restoring /etc configs (if present)..."
copy_if_exists () { [ -f "$1" ] && sudo cp -f "$1" "$2" || true; }
copy_if_exists "$ROOT/system/mkinitcpio.conf" /etc/mkinitcpio.conf
copy_if_exists "$ROOT/system/locale.gen"      /etc/locale.gen
copy_if_exists "$ROOT/system/locale.conf"     /etc/locale.conf
copy_if_exists "$ROOT/system/vconsole.conf"   /etc/vconsole.conf
[ -f "$ROOT/system/grub.default" ] && sudo cp -f "$ROOT/system/grub.default" /etc/default/grub || true

echo "[7] Regenerating locales and initramfs..."
grep -q '^[^#]*UTF-8' /etc/locale.gen && sudo locale-gen || true
[ -f /etc/mkinitcpio.conf ] && sudo mkinitcpio -P || true

echo "[8] Enabling systemd-networkd, resolved, timesyncd, and iwd..."
sudo systemctl enable --now systemd-networkd.service systemd-resolved.service systemd-timesyncd.service || true
sudo systemctl enable --now iwd.service || true

echo "[9] Enabling services and timers (from snapshot)..."
"$ROOT/scripts/enable-services.sh"

echo "[10] Post-install adjustments..."
# Add user to docker group (requires re-login)
if getent group docker >/dev/null 2>&1; then
  sudo usermod -aG docker "$USER" || true
fi

echo "✔ Bootstrap completed. Reboot if GRUB/initramfs or user groups were modified."

