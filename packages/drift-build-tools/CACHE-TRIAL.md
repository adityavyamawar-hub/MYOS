# Drift compiler cache and zlib trials

**Decision**   Keep compiler caching optional for repeated builds. Retain
the existing system libraries. No matched comparison established a lead
over CachyOS.

Two diskless QEMU/KVM guests used 2 vCPUs and 3072 MiB RAM each. One
used the MyOS Cove ISO kernel and selected base files. The other used
CachyOS kernel and equivalent base files. Both used the same GCC 16.2.1,
assembler, Make and support libraries from CachyOS as test instruments,
plus Arch ccache 4.14.1 and Hyperfine 2.0.0. No CachyOS tools or settings
were added to the distribution. Desktop and background services were absent.

## Elapsed time in milliseconds

Median (minimum–maximum) over ten measured runs per row and guest after
two warmups. All measured rounds were kept. The guest order reversed each
round. Within each guest the variant order reversed in pairs. We required
a difference above twice the larger sample standard deviation.

| Task | MyOS | CachyOS |
| --- | ---: | ---: |
| No compiler cache | 850.36 (766.11–1595.77) | 844.41 (754.42–954.38) |
| Empty compiler cache | 891.66 (807.57–1177.30) | 910.15 (800.66–1052.79) |
| Primed cache, unchanged sources | 29.30 (20.57–42.13) | 26.33 (18.87–31.94) |
| Primed cache after one edit | 80.37 (68.97–113.04) | 81.02 (71.35–90.34) |
| Compress, generic | 263.80 (242.71–362.12) | 257.37 (243.58–301.99) |
| Compress, x86-64-v3 | 269.49 (240.05–510.72) | 257.13 (244.16–346.45) |
| Compress, PGO | 252.45 (238.71–386.69) | 246.98 (233.07–264.75) |
| Decompress, generic | 29.51 (27.68–43.02) | 28.87 (27.13–31.25) |
| Decompress, x86-64-v3 | 31.38 (28.35–42.60) | 28.36 (26.93–42.72) |
| Decompress, PGO | 28.67 (27.19–44.69) | 28.23 (27.10–29.91) |

## What improved

- Rebuilding nine unchanged zlib core C objects with all outputs removed
  saved 96.55% on MyOS and 96.88% on CachyOS. Existing up-to-date Make
  targets should generally be left alone. The largest benefit is after
  removing build outputs or returning to previously compiled sources.
- The first cached build took 4.86% more time on MyOS. The cost difference
  was inconclusive. With a real edit, eight objects came from the cache and
  one was recompiled. The changed object matched a separate GCC compile.
  No uncached timing for the edited input was taken.
- PGO means the compiler uses measurements from a separate training run.
  On MyOS the compression and decompression medians improved 4.30% and
  2.85%. Neither cleared the variability threshold. Training and rebuilding
  the library are extra work excluded from these runtime timings.
- Targeting x86-64-v3 raised the MyOS medians by 2.16% and 6.32%.
  Neither was conclusive. No CPU-specific default was justified.

## Correctness and scope

All 24 timing boots completed, including two warmup pairs. Each run
compared all nine object digests, tested a source edit, and checked
the generic, CPU-specific and profile-guided zlib outputs byte for byte.
The three private static builds linked into the upstream zpipe tool.
All produced the same 2,664,040-byte compressed file from the 6 MiB
held-out input. Both guests also passed round trips and rejected truncated
streams at five input sizes. Header changes invalidated the cache, failed
compiles returned errors, and bypasses for profiling, disabled caching and
an absent ccache executable worked.

The cache tool was tested directly. The optional Arch package recipe was
not built or installed. System zlib, compiler flags, kernels, boot settings
and the ISO remain unchanged. A new 24-hour soak, a complete desktop run,
a full-distribution build and physical hardware validation were not run.
These trials cover one source project and one held-out runtime workload.
