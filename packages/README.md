# MyOS optimized packages • 0.18

The preview ISO has a local pacman repository at `/opt/myos/optimized`.
It is built separately from Arch and the existing MyOS desktop packages.
No background service, mirror or new public signing key is installed.

| Package | Where it runs | Safe fallback |
| --- | --- | --- |
| drift-core | Preferences reads Connections, Appearance and Power on demand | The original drift-control handles all writes, other pages and unsuccessful native queries |
| myos-lz4 | Use `myos-lz4` directly or [opt in for one shell](myos-lz4/README.md) | The entry point checks the CPU before launching the private v3 executable. Other CPUs use the stock lz4 program |

Settings → Devices → Wi-Fi and Bluetooth opens the Connections panel.
The Rust executable reads service status in one systemctl call. It cannot
change a setting. This measures a panel data request, not a whole app launch.
The standard lz4 command and shared library are unchanged. The new CLI uses
the upstream LZ4 source pinned by the package checksum, a v3 target and a
register allocation hint in XXH32. It still verifies checksums.

## Build in a disposable Arch x86-64 guest

Use a v3-capable build CPU for the private CLI tests. Provision base-devel,
rust, git, meson, ninja, lz4 and the runtime dependencies in the PKGBUILDs.
From the source root, as a regular user, choose a new output directory.

```sh
packages/build "$PWD/myos-opt"
(cd myos-opt && sha256sum -c SHA256SUMS && bsdtar tf myos-opt.db)
```

The output is a local, **unsigned** package set. Only use artifacts you built
in a trusted environment. SHA-256 detects changes against a trusted manifest.
It cannot identify the publisher. Do not enable an unsigned network mirror.
For distribution, sign both packages and the database with a separately
managed release key, provision the public key and require verified signatures.

## Check an image

```sh
pacman -Qkk drift-core myos-lz4 myos-drift
(cd /opt/myos/optimized && sha256sum -c SHA256SUMS)
drift-core state devices
drift-control state devices
myos-lz4 -c /usr/bin/drift-core | lz4 -dc | cmp - /usr/bin/drift-core
```

The preview uses the existing GPU image as its base. The lab stages the
packages with pacman in a private build root, rebuilds the desktop package
with the new Preferences.qml and includes both the databases and payloads.
The legacy repack-018 workflow requires an unchanged package list and is
not used here. Plain build-live without a local repository still works via
the Python path. Remove the optional packages only with pacman in a test
installation. Never replace /usr/bin/lz4 or a shared library by hand.

## Prepare a clean image overlay

In an unprivileged build guest with fakeroot, copy the target's pacman
local database out of the **unmodified** image. Use a new output directory.
The database directory must be named `local`.

```sh
packages/stage "$PWD/myos-opt" "$PWD/base/var/lib/pacman/local" "$PWD/overlay"
```

This prepares only the two new packages, local pacman records and the
offline repository for an image builder. Pack this overlay as root-owned,
preserving file modes, symlinks and modification times. Do not copy it
over a running installation. Include the Preferences.qml change in the
separate desktop package. To run the parity check on this release, use
`python /run/archiso/bootmnt/myos/core.py` from a live Drift terminal.

## Matched lab results

Two virtual CPUs, 3072 MiB, EFI, identical SATA controllers and VBoxVGA
on the two command-line benchmark guests. Each round ran just one guest at
a time. VM order and command order reversed on alternate rounds. Two
warm-up rounds preceded ten timed rounds, with one extra hyperfine warm-up
per command each round. Times are median milliseconds. The client on each
guest ran the same Drift code. This is not a benchmark of the native
CachyOS settings app or of the live ISO as a whole.

| Query or CLI | MyOS baseline | MyOS new | CachyOS baseline | CachyOS same new code |
| --- | ---: | ---: | ---: | ---: |
| Connections state | 55.22 | 7.59 | 45.97 | 6.49 |
| LZ4 decompress | 85.39 | 57.55 | 55.86 | 54.34 |
| LZ4 compress | 106.38 | 95.33 | 90.62 | 86.30 |

The Rust query includes shell dispatch. For LZ4 we measured the private
binary directly against each guest's installed lz4. Both encoded the
110,489,600-byte archive to identical 47,894,526-byte frames. Only the
MyOS query improvement cleared twice the larger sample standard deviation
in the before/after tests on MyOS. Neither LZ4 change qualifies, so both
system defaults stay unchanged. No cross-system lead cleared that margin
when both ran the new code.

## Optional development tool

[Drift Make](drift-build-tools/README.md) is a standalone, opt-in GNU
Make launcher for parallel-safe builds. It is separate from the runtime
package set. See the [matched VM results](drift-build-tools/RESULTS.md)
for timings and limits.
