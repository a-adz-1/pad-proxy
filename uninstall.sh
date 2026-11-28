#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (C) 2026 the pad-proxy authors
# Removes pad-proxy and un-hides the original controllers.
# Your settings and controller list in ~/.config/pad-proxy are kept.
set -euo pipefail

sudo systemctl disable --now pad-proxy.service 2>/dev/null || true
sudo rm -f /etc/systemd/system/pad-proxy.service
if [[ -f /etc/udev/rules.d/72-pad-proxy.rules ]]; then
    sudo rm -f /etc/udev/rules.d/72-pad-proxy.rules
    sudo udevadm control --reload
    sudo udevadm trigger --action=change --subsystem-match=input --subsystem-match=hidraw
fi
sudo systemctl daemon-reload
if [[ -d $HOME/homebrew/plugins/pad-proxy ]]; then
    sudo rm -rf "$HOME/homebrew/plugins/pad-proxy"
    sudo systemctl restart plugin_loader.service 2>/dev/null || true
fi
rm -f "$HOME/.local/bin/pad-proxy" "$HOME/.local/share/applications/pad-proxy-controllers.desktop"
rm -rf "$HOME/.local/share/pad-proxy"
echo "pad-proxy removed. Settings left in ~/.config/pad-proxy."
