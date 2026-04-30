#!/usr/bin/env bash
# install.sh - System-wide Ctrl+Backspace / Ctrl+Delete word-delete on X11 Ubuntu via keyd.
#
# Run with sudo:
#   sudo bash install.sh
#
# What this does:
#   1. Clones rvaiya/keyd into /tmp/keyd (if not already there).
#   2. Builds it (`make`) and installs it (`make install`) — keyd is not in Ubuntu's apt repos.
#   3. Writes the keyd config to /etc/keyd/default.cfg.
#   4. Enables and starts the keyd systemd service.
#
# Result (system-wide, every app):
#   Ctrl+Backspace  -> emits Ctrl+w  (delete word backward in readline / most TUIs / many GUIs)
#   Ctrl+Delete     -> emits Alt+d   (delete word forward in readline / most TUIs / many GUIs)
#
# Emergency keyd kill (if keyboard becomes unusable): hold backspace + escape + enter together.
# Or from another machine / TTY: sudo systemctl stop keyd
#
# Tested on Ubuntu with X11 session, GNOME terminal, keyd v2.6.0.

set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "This script must be run as root (sudo bash install.sh)" >&2
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
KEYD_SRC_DIR="/tmp/keyd"
KEYD_REPO_URL="https://github.com/rvaiya/keyd"
KEYD_CONFIG_SRC="${SCRIPT_DIR}/default.cfg"
KEYD_CONFIG_DST="/etc/keyd/default.cfg"

echo "==> Cloning keyd source into ${KEYD_SRC_DIR}"
if [[ -d "${KEYD_SRC_DIR}/.git" ]]; then
    echo "    (already present, pulling latest)"
    git -C "${KEYD_SRC_DIR}" pull --ff-only || true
else
    rm -rf "${KEYD_SRC_DIR}"
    git clone --depth 1 "${KEYD_REPO_URL}" "${KEYD_SRC_DIR}"
fi

echo "==> Building keyd"
make -C "${KEYD_SRC_DIR}"

echo "==> Installing keyd"
make -C "${KEYD_SRC_DIR}" install

echo "==> Writing keyd config to ${KEYD_CONFIG_DST}"
mkdir -p "$(dirname "${KEYD_CONFIG_DST}")"
cp "${KEYD_CONFIG_SRC}" "${KEYD_CONFIG_DST}"

echo "==> Enabling and starting keyd.service"
systemctl daemon-reload
systemctl enable --now keyd

echo "==> Reloading keyd config"
keyd reload || true

echo "==> Service status:"
systemctl --no-pager --full status keyd | head -20

echo
echo "Done."
echo "Test in any app: type 'one two three', Ctrl+Backspace deletes 'three', Ctrl+Delete deletes the next word."
echo "Emergency keyd kill: hold backspace + escape + enter together."
