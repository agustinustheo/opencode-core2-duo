#!/usr/bin/env bash
# Upgrade OpenCode and make it run through QEMU again.
# Usage: opencode upgrade [version]
# Also accepts "opencode upgrade --method <name>" (T3 Code sends "--method curl").
# The method is ignored: this always uses the official curl installer.
set -euo pipefail
root=$(dirname "$(readlink -f -- "${BASH_SOURCE[0]}")")
version=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    -m|--method) shift; shift || true ;;
    --method=*) shift ;;
    -*) echo "Unknown option: $1" >&2; exit 2 ;;
    *) version=${1#v}; shift ;;
  esac
done
curl -fsSL https://opencode.ai/v2/install | bash -s -- --no-modify-path ${version:+--version "$version"}
"$root/install.sh"
"$HOME/.opencode/bin/opencode" service restart
