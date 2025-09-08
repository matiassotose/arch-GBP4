# Arch Setup

This repository is designed to **backup and restore my Arch Linux environment** (Arch + Hyprland + yay).

## What’s included
- **Package lists**
  - Explicit packages installed from official repositories
  - AUR/foreign packages installed with yay
- **Dotfiles**
  - Managed with [GNU Stow](https://www.gnu.org/software/stow/) for easy symlink management
- **System configuration**
  - Selected files from `/etc` such as `pacman.conf`, `mkinitcpio.conf`, `locale.conf`, etc.
- **Enabled services and timers**
  - Both system-level and user-level services, captured with `systemctl`

## Usage

### Backup (on an existing machine)
```bash
./scripts/backup.sh
git add .
git commit -m "Update backup"
git push
```

### Restore (on a fresh Arch install)
```bash
./scripts/bootstrap.sh
```

This will:
1. Install `yay` if it's missing
2. Restore official and AUR packages
3. Symlink dotfiles with Stow
4. Copy back common `/etc` configs
5. Enable services and timers

## Notes
- Sensitive information (SSH keys, Wi-Fi configs, secrets) is excluded via `.gitignore`.
- Hyprland configuration is stored under `dotfiles/hypr/`.
- If you modify GRUB, mkinitcpio, or locales, remember to regenerate and reboot.

