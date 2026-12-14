#!/bin/sh
# Install the Flory login theme for SDDM.
# Needs sudo. Does not restart SDDM; log out to see the theme.
set -eu

src="$(cd "$(dirname "$0")/theme" && pwd)"
dest=/usr/share/sddm/themes/flory

echo "==> copying theme to $dest"
sudo rm -rf "$dest"
sudo cp -a "$src" "$dest"

echo "==> selecting the theme in /etc/sddm.conf.d/20-flory.conf"
sudo mkdir -p /etc/sddm.conf.d
sudo tee /etc/sddm.conf.d/20-flory.conf >/dev/null <<'CONF'
[Theme]
Current=flory
CONF

echo "==> done. Log out to load the theme."
echo "    Previous theme: see the Current= line in /etc/sddm.conf"
echo "    Uninstall: sudo rm /etc/sddm.conf.d/20-flory.conf /usr/share/sddm/themes/flory"
