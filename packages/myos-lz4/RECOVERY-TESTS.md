# Drift 0.18 recovery measurements

## Scope

These results compare two specific benchmark VMs. Both identify as Arch
Linux and use ext4. The MyOS tuning guest runs 7.3.9-arch1-1. The CachyOS
benchmark guest runs 7.3.9-1-cachyos and uses the CachyOS repositories.
Neither has Drift's Btrfs recovery tool or Snapper. No result here ranks
the distributions as a whole or compares native boot menu rollback.

Both guests use 2 vCPUs at 100%, 3072 MiB RAM, EFI, a VDI on two-port
Intel AHCI and VBoxVGA with 8 MiB of video RAM and 3D off. They ran one
at a time. In each set we reversed guest order in alternate rounds and
excluded two warm-up rounds before ten measured rounds. Each table shows
the median followed by the minimum and maximum.

## LZ4

Milliseconds per archive. Lower is better.

| Task | MyOS stock | MyOS helper | CachyOS stock | Same helper on CachyOS |
|---|---:|---:|---:|---:|
| Compress | 108.555 (93.536–164.073) | 97.179 (86.570–118.092) | 95.740 (85.381–146.843) | 91.319 (84.605–152.376) |
| Decode to null | 81.842 (67.785–115.221) | 61.913 (49.528–95.994) | 60.103 (49.995–101.847) | 59.713 (50.834–101.669) |
| Restore to file | 96.240 (69.677–144.407) | 76.395 (55.576–146.241) | 65.922 (54.656–155.453) | 62.678 (54.625–130.702) |
| Compress × 8 | 109.029 (96.870–130.938) | 101.306 (89.100–131.182) | 93.621 (87.318–131.152) | 91.252 (86.719–132.622) |
| Decode × 8 | 83.501 (73.286–98.209) | 65.218 (56.374–83.469) | 60.109 (56.752–111.070) | 58.679 (55.588–87.833) |

The 110,489,600-byte input and 47,894,526-byte frame matched across both
guests. The helper uses the same CPU selector and v3 binary as the current
LZ4 ISO. It ran from a temporary, process-local command path. The production
package and default system path were unchanged. Hyperfine 2.0.0 ran five
measurements after two more warm-ups in each measured round, for 50 single
samples per case. The batches had ten samples of eight commands each.

- Encode used `lz4 -1 -T2 -c input.tar`. Decode used `lz4 -d -c input.lz4`.
  Both wrote to the null device.
- Restore used `lz4 -d input.lz4 restored.tar` on a temporary RAM filesystem.
  Each run started with the output absent. A byte comparison was requested
  outside the timer after each command and the final SHA-256 checked in each
  round. The timing excludes USB, persistent storage, unpacking a tar archive
  and the separate safe restore script.
- We kept every measured result, including the first-run outliers that
  Hyperfine reported. These runs had substantial timing variation.

## Recovering after a bad package update

Seconds, ten timed recoveries per guest. Totals are measured end to end.

| Step | MyOS tuning guest | CachyOS benchmark guest |
|---|---:|---:|
| Snapshot restore | 0.052 (0.050–0.091) | 0.062 (0.040–0.071) |
| Boot and health checks | 14.520 (13.441–19.129) | 13.531 (9.186–13.849) |
| End-to-end recovery | 14.570 (13.518–19.196) | 13.603 (9.237–13.911) |

We installed version 1 of a local test package with pacman in a private
package root in each disposable guest. A working restore read a test backup.
An actual pacman upgrade to version 2 introduced a deliberate filename
mistake and the restore failed in both guests. Both disk states were captured
while powered off. The operating system's own package database was untouched.

Each test first selected the broken VM state with the machine off. The host
monotonic timer started immediately before the VirtualBox command to restore
the known-good snapshot. It stopped after a fresh guest boot, SSH readiness,
healthy system and user services, version 1 confirmation and a byte-matched
restore. Each successful recovery had its own guest boot ID. The check
retried at 250 ms intervals after failed SSH probes. Startup and polling
include VirtualBox overhead. Detection and shutdown are outside the timer.
The data does not measure a real failed kernel update or an installed
desktop login. A full VM snapshot also rewinds the user's home directory.
This is a lab test only. Drift's native snapshots preserve home separately.

## How to read the differences

The reference is the comparison column. The tested command is the MyOS
helper. Recovery compares the MyOS VM with the CachyOS VM. Positive savings
mean less elapsed time. The acceptance threshold is twice the larger sample
standard deviation. An absolute difference at or below it is inconclusive.
The required and observed differences share the unit in the test name.

| Test | Reference | Saved | Difference | Required | Verdict |
|---|---|---:|---:|---:|---|
| encode x1 ms | MyOS bench stock | +10.48% | +11.376 | 31.462 | no effect |
| encode x1 ms | CachyOS bench stock | -1.50% | -1.439 | 35.326 | no effect |
| decode x1 ms | MyOS bench stock | +24.35% | +19.929 | 21.352 | no effect |
| decode x1 ms | CachyOS bench stock | -3.01% | -1.810 | 27.824 | no effect |
| restore x1 ms | MyOS bench stock | +20.62% | +19.844 | 36.266 | no effect |
| restore x1 ms | CachyOS bench stock | -15.89% | -10.473 | 43.659 | no effect |
| encode x8 ms | MyOS bench stock | +7.08% | +7.723 | 25.829 | no effect |
| encode x8 ms | CachyOS bench stock | -8.21% | -7.685 | 29.614 | no effect |
| decode x8 ms | MyOS bench stock | +21.90% | +18.283 | 16.766 | faster |
| decode x8 ms | CachyOS bench stock | -8.50% | -5.110 | 35.194 | no effect |
| snapshot_s | CachyOS bench | +16.18% | +0.010 | 0.028 | no effect |
| boot_check_s | CachyOS bench | -7.31% | -0.989 | 4.289 | no effect |
| total_s | CachyOS bench | -7.11% | -0.968 | 4.292 | no effect |

## Decision

Only repeated decoding cleared the threshold versus stock MyOS in the
LZ4 tests. The single archive and file restore medians improved versus
stock MyOS but the reductions were within measured variation. The default
system LZ4 remains unchanged. Use the optional CPU-selected shell to try
it on representative data. Trial results are not a long-term stability
claim.
