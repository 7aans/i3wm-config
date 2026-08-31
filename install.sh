#!/bin/bash

set -e

# ==========================================
# i3wm-config installer
# Arch Linux + i3
# ==========================================

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config/i3wm-config-backup/$(date '+%Y-%m-%d_%H-%M-%S')"

echo "=========================================="
echo "        i3wm-config installer"
echo "=========================================="
echo

# ------------------------------------------
# Check OS
# ------------------------------------------

if [[ ! -f /etc/arch-release ]]; then
    echo "ERROR: This installer is designed for Arch Linux."
    exit 1
fi

# ------------------------------------------
# Check sudo
# ------------------------------------------

if ! command -v sudo >/dev/null 2>&1; then
    echo "ERROR: sudo is required."
    exit 1
fi

# ------------------------------------------
# Install packages
# ------------------------------------------

echo "[1/5] Installing packages..."

sudo pacman -S --needed --noconfirm $(grep -vE '^[[:space:]]*#|^[[:space:]]*$' "$REPO_DIR/packages.txt")

echo "Packages installed."
echo

# ------------------------------------------
# Backup existing configs
# ------------------------------------------

echo "[2/5] Backing up existing configurations..."

mkdir -p "$BACKUP_DIR"

backup_file() {
    local file="$1"

    if [[ -f "$HOME/$file" ]]; then
        mkdir -p "$BACKUP_DIR/$(dirname "$file")"
        cp "$HOME/$file" "$BACKUP_DIR/$file"
    fi
}

backup_file ".config/i3/config"
backup_file ".config/i3status/config"
backup_file ".config/rofi/config.rasi"
backup_file ".config/ghostty/config.ghostty"
backup_file ".config/btop/btop.conf"

echo "Backup location:"
echo "$BACKUP_DIR"
echo

# ------------------------------------------
# Create directories
# ------------------------------------------

echo "[3/5] Creating configuration directories..."

mkdir -p \
    "$HOME/.config/i3" \
    "$HOME/.config/i3status" \
    "$HOME/.config/rofi" \
    "$HOME/.config/ghostty" \
    "$HOME/.config/btop" \
    "$HOME/.local/bin" \
    "$HOME/Pictures/Wallpapers" \
    "$HOME/Pictures/Screenshot"

# ------------------------------------------
# Install configuration files
# ------------------------------------------

echo "[4/5] Installing configuration files..."

cp "$REPO_DIR/config/i3/config" \
   "$HOME/.config/i3/config"

cp "$REPO_DIR/config/i3status/config" \
   "$HOME/.config/i3status/config"

cp "$REPO_DIR/config/rofi/config.rasi" \
   "$HOME/.config/rofi/config.rasi"

cp "$REPO_DIR/config/ghostty/config.ghostty" \
   "$HOME/.config/ghostty/config.ghostty"

cp "$REPO_DIR/config/btop/btop.conf" \
   "$HOME/.config/btop/btop.conf"

# ------------------------------------------
# Install scripts
# ------------------------------------------

cp "$REPO_DIR/scripts/screenshot-area" \
   "$HOME/.local/bin/screenshot-area"

cp "$REPO_DIR/scripts/prtsc-screenshot.sh" \
   "$HOME/.local/bin/prtsc-screenshot.sh"

chmod +x "$HOME/.local/bin/screenshot-area"
chmod +x "$HOME/.local/bin/prtsc-screenshot.sh"

echo "Configuration files installed."
echo

# ------------------------------------------
# Enable required services
# ------------------------------------------

echo "[5/5] Enabling system services..."

sudo systemctl enable NetworkManager.service
sudo systemctl enable bluetooth.service
sudo systemctl enable sddm.service

# PipeWire services are user services.
systemctl --user enable pipewire.service
systemctl --user enable pipewire-pulse.service
systemctl --user enable wireplumber.service

echo
echo "=========================================="
echo "Installation complete!"
echo "=========================================="
echo
echo "A backup was created at:"
echo "$BACKUP_DIR"
echo
echo "Restart i3 or log out and log back in."
echo