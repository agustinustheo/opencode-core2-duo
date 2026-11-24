#!/usr/bin/env bash
# Upgrade OpenCode and make it run through QEMU again.
# Usage: opencode upgrade [version]
set -euo pipefail
root=$(dirname "$(readlink -f -- "${BASH_SOURCE[0]}")")
curl -fsSL https://opencode.ai/v2/install | bash -s -- --no-modify-path ${1:+--version "$1"}
"$root/install.sh"
"$HOME/.opencode/bin/opencode" service restart
