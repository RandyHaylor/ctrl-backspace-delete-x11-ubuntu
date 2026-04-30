#!/usr/bin/env bash
# uninstall.sh - Stop and disable keyd, remove the config.
# Does NOT uninstall the keyd binary itself (run `make uninstall` from /tmp/keyd if you want that).

set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "This script must be run as root (sudo bash uninstall.sh)" >&2
    exit 1
fi

echo "==> Stopping and disabling keyd.service"
systemctl disable --now keyd || true

echo "==> Removing /etc/keyd/default.cfg"
rm -f /etc/keyd/default.cfg

echo "Done. keyd binary still installed at /usr/local/bin/keyd; remove with 'make uninstall' from the keyd source tree if desired."
