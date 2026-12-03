#!/usr/bin/env bash
# Keep the OpenCode background server running at http://127.0.0.1:4096.
# T3 Code does not start this server. It only connects to it.
# Run ./install.sh first. No root.
set -euo pipefail
root=$(dirname "$(readlink -f -- "${BASH_SOURCE[0]}")")
units="$HOME/.config/systemd/user"
mkdir -p "$HOME/.local/bin" "$units"
for f in opencode-server-ensure opencode-server-check; do
  install -m 755 "$root/server/$f" "$HOME/.local/bin/$f"
done
for f in opencode-server.service opencode-server-check.service opencode-server-check.timer; do
  install -m 644 "$root/server/$f" "$units/$f"
done
systemctl --user daemon-reload
systemctl --user enable --now opencode-server.service opencode-server-check.timer
echo 'The OpenCode server starts at login. A timer starts it again if it is down or hung.'
