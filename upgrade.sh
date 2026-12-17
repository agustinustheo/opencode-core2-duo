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
# On failure, say which step broke as the last line. T3 Code shows the start of
# the output, which is mostly the download progress bar.
trap 'echo "opencode upgrade failed (exit $?) at: $BASH_COMMAND" >&2' ERR
# opencode-server-check.timer restarts the server whenever it does not answer.
# The upgrade stops the server on purpose for minutes (QEMU is slow), and a
# restart from the timer breaks "service restart" below. Pause the timer.
timer=opencode-server-check.timer
if systemctl --user is-active --quiet "$timer"; then
  systemctl --user stop "$timer"
  trap 'systemctl --user start "$timer"' EXIT
fi
# The official installer stops if the CPU has no SSE4.2 or POPCNT. QEMU
# supplies these instructions, so disable that CPU check.
installer=$(curl -fsSL https://opencode.ai/v2/install)
cpu_check='if [ -n "$missing_cpu" ]; then'
if ! grep -qF -- "$cpu_check" <<<"$installer"; then
  echo "opencode upgrade failed: the CPU check in the official installer changed. Update upgrade.sh." >&2
  exit 1
fi
bash -s -- --no-modify-path ${version:+--version "$version"} <<<"${installer//"$cpu_check"/if false; then}"
"$root/install.sh"
# Restart through opencode-server.service if install-server.sh installed it.
# The server then stays in that service, and the service tells T3 Code to
# refresh its providers.
if systemctl --user is-enabled --quiet opencode-server.service 2>/dev/null; then
  "$HOME/.opencode/bin/opencode" service stop
  systemctl --user restart opencode-server.service
else
  "$HOME/.opencode/bin/opencode" service restart
fi
