# LZ4 worker buffer trial

The previous MyOS run reduced median compression time from 92.72 to 85.39 ms,
a 7.91% saving relative to stock MyOS. Reaching a 10% saving required another
2.09 percentage points, about 2.27% off the previously optimized time. The
comparisons below use fresh, alternating measurements for all three commands.
A negative saving means the trial took longer.

## What changed in the trial

A user-space CPU profile of the previous encoder attributed 77.19% of samples
to the fast compression routine and 16.35% to the frame checksum update.
The profile covered eight encodes and 881 task-clock samples. These proportions
describe sampled CPU time, not a prediction of the speedup.

The trial used the pinned LZ4 1.11.1 source and GCC build in this repository.
In `lib/lz4frame.c`, each eligible worker reserved enough additional space for
one worst-case block. For a 4 MiB block this is about 16 KiB per output slot.
For independent fast blocks without a dictionary, the code passed the full
compression bound only when the available buffer covered it, including the
frame header and checksum. This allows LZ4's existing fast path. The decoder,
thread count, level, CPU selector and checksum verification were unchanged.
The frame still stores the original data if compressing it would not save space.

## Single archive

The tables report median milliseconds per archive and the minimum and maximum.
There are 50 measurements per guest, command and direction. Stock means the
guest's own `/usr/bin/lz4`. Previous and candidate are the same MyOS builds
on both systems, selected through the same CPU check.

| Guest | Command | Compress (ms) | Decompress (ms) |
|---|---|---:|---:|
| MyOS | stock | 95.21 (90.28–103.10) | 70.97 (65.83–102.90) |
| MyOS | previous | 87.26 (82.36–93.69) | 54.83 (49.13–75.87) |
| MyOS | candidate | 87.42 (83.71–99.40) | 56.30 (50.12–69.95) |
| CachyOS | stock | 89.55 (82.45–101.15) | 55.35 (49.55–75.31) |
| CachyOS | previous | 87.18 (83.68–124.82) | 58.25 (49.35–114.05) |
| CachyOS | candidate | 88.40 (81.92–99.75) | 54.10 (49.31–107.92) |

| MyOS trial compared with | Work | Time saved | Difference (ms) | Required (ms) | Verdict |
|---|---|---:|---:|---:|---|
| MyOS stock | decode | +20.67% | +14.67 | 13.88 | faster |
| MyOS previous | decode | -2.69% | -1.47 | 9.33 | no effect |
| CachyOS stock | decode | -1.71% | -0.95 | 10.26 | no effect |
| CachyOS candidate | decode | -4.07% | -2.20 | 19.66 | no effect |
| MyOS stock | encode | +8.18% | +7.79 | 6.26 | faster |
| MyOS previous | encode | -0.19% | -0.17 | 6.20 | no effect |
| CachyOS stock | encode | +2.38% | +2.13 | 7.53 | no effect |
| CachyOS candidate | encode | +1.11% | +0.98 | 8.59 | no effect |

## Eight consecutive commands

Ten measured batches per guest, command and direction. Each batch time is
divided by eight. These are separate results from the single-archive test.

| Guest | Command | Compress (ms) | Decompress (ms) |
|---|---|---:|---:|
| MyOS | stock | 97.00 (93.88–105.53) | 71.79 (66.44–75.48) |
| MyOS | previous | 88.76 (84.72–92.62) | 55.07 (52.53–59.33) |
| MyOS | candidate | 88.66 (84.07–96.06) | 55.20 (52.79–60.56) |
| CachyOS | stock | 89.16 (86.87–98.94) | 59.40 (53.85–73.83) |
| CachyOS | previous | 89.55 (85.27–94.33) | 55.47 (53.65–60.52) |
| CachyOS | candidate | 87.44 (83.47–92.24) | 57.28 (53.13–59.90) |

| MyOS trial compared with | Work | Time saved | Difference (ms) | Required (ms) | Verdict |
|---|---|---:|---:|---:|---|
| MyOS stock | decode | +23.11% | +16.59 | 5.54 | faster |
| MyOS previous | decode | -0.25% | -0.14 | 5.20 | no effect |
| CachyOS stock | decode | +7.07% | +4.20 | 11.36 | no effect |
| CachyOS candidate | decode | +3.63% | +2.08 | 5.20 | no effect |
| MyOS stock | encode | +8.60% | +8.34 | 7.29 | faster |
| MyOS previous | encode | +0.11% | +0.10 | 6.21 | no effect |
| CachyOS stock | encode | +0.56% | +0.50 | 6.97 | no effect |
| CachyOS candidate | encode | -1.39% | -1.22 | 6.21 | no effect |

## Method

Both VirtualBox VMs used two vCPUs, 3072 MiB, EFI, VDI, Intel AHCI with two
ports, VBoxVGA with 8 MiB and 3D off. They ran one at a time. The guest order,
order of the three commands and order of compression and decompression
reversed each round. We discarded two warm-up rounds, then kept every sample
from ten measured rounds. Each five-run single test had two more warm-ups.
The eight-command batches ran once per round after the single tests.
The comparisons require a difference in medians greater than twice the larger
sample standard deviation. A verdict of “no effect” means that the difference
did not clear that threshold. It does not prove identical speeds.

Hyperfine 2.0.0 ran `-1 -T2 -c input.tar` and `-d -c input.lz4`, with output
sent to the null device. Separate integrity checks covered the 110,489,600-byte
input, its 47,894,526-byte compressed frame and decoded bytes. The test used
the matched MyOS tuning and CachyOS benchmark guests. It measures the CLI
with a warm file cache. It does not measure the desktop, a cold USB drive,
the whole distribution or live media throughput.

## Decision

Reject the worker patch. For a single archive it took 0.17 ms longer to
compress and 1.47 ms longer to decompress than the previous helper.
Neither difference cleared the required margins of 6.20 ms and 9.33 ms.
The eight-command results also showed no reliable improvement.

Keep the existing optional CPU selector. Compared with stock MyOS it
saved 8.35% on compression and 22.75% on decompression for one archive.
Those savings cleared the spread threshold but fell short of the 10%
and 23.3% goals in this run. Its median times were 2.56% and 0.95% below
stock CachyOS respectively. Those differences are too small to call a win.
The trial and previous helper both passed the 100 additional block boundary
checks and the existing CLI and fallback tests. These checks do not establish
long-term stability. No system-wide default was changed.
