# Troubleshooting

## `Illegal instruction` or `Server process terminated by SIGILL`

The native binary started without QEMU.

- Run `./install.sh` again. An OpenCode upgrade puts a native binary in
  `~/.opencode/bin/opencode`.
- Make sure that the rule is enabled:
  `cat /proc/sys/fs/binfmt_misc/opencode-qemu`.
- If you moved this repository, run `./install.sh` again. The rule contains
  the full path of `bin/opencode-qemu`.

## `Location plugins did not finish activating`

The first request after a cold server start can time out under emulation.
Wait some seconds and do the command again. The server continues to run in the
background, so the next requests are faster.

## OpenCode is slow

QEMU translates each instruction. A cold start takes approximately 5 seconds
on a Core 2 Duo P8600. Keep the background server running.

## Update in T3 Code fails with `exited with code 1`

The output shows only the download progress, for example `96.3%`.

Cause: `opencode-server-check.timer` found no server during the upgrade and
restarted it. That restart stopped `opencode service restart` in `upgrade.sh`.

`upgrade.sh` now stops the timer while it runs. If the fault occurs again:

- Run `opencode upgrade` in a terminal. The last line shows the step that failed.
- Make sure that the timer runs again: `systemctl --user is-active opencode-server-check.timer`.

## Update in T3 Code says "could not verify the provider version"

Cause: T3 Code runs `opencode --version` and waits 10 seconds. Through QEMU,
this command takes approximately 6 seconds. When the system is busy, for
example during system updates, it takes more than 10 seconds.

`install.sh` now records the version in the launcher. The launcher prints it
without QEMU, if the size of the binary did not change. `opencode upgrade`
runs `install.sh`, so the recorded version stays correct.

## Update fails with `This CPU is not supported`

The output shows:
`OpenCode needs an x86-64 CPU with SSE4.2 and POPCNT`.

Cause: the official installer now examines the CPU flags before it downloads
OpenCode. A Core 2 Duo does not have these flags, thus the installer stops.

`upgrade.sh` now disables this check before it runs the installer, because
QEMU supplies these instructions. If the installer changes its check,
`upgrade.sh` stops with `the CPU check in the official installer changed`.
Then, update the `cpu_check` text in `upgrade.sh`.
