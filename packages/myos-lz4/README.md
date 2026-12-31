# Using the faster LZ4 command in MyOS

## Recovery and endurance checks

The [live tools](live/README.txt) support recovery to a new file and a
24-hour desktop check. See the [comparison](RECOVERY-TESTS.md) for the
measured guest workloads and limits of the rollback test.

## LZ4 live tools ISO

Open a terminal in the live desktop. Run the compatibility check, then
start an isolated Bash shell. Type `exit` when you are done.

```bash
bash /run/archiso/bootmnt/myos/lz4/start --check
bash /run/archiso/bootmnt/myos/lz4/start
```

The shell uses a temporary link to the existing CPU selector. The launcher
is in [live/start](live/start). For an incremental build from the Efficient
image, place [live](live/) at `/myos/lz4` on the ISO. The live system,
installer, package list and normal command defaults are unchanged.

The [worker buffer test](WORKER-TRIAL.md) found no reliable improvement
over the current helper. Run `python -B tests/lz4_blocks.py` on a disposable
MyOS guest with the selector installed to check 100 input and mode combinations.

## Efficient ISO

If you have the existing Efficient ISO, you can use its CPU selector in
an interactive Bash tab without installing anything.

```bash
alias lz4=/usr/bin/myos-lz4
```

Use `unalias lz4` to switch back in that tab. This shortcut affects Bash
commands entered interactively. The ISO already has the optimized program.

## Scripts and child processes

The optional myos-lz4 package revision 1.11.1-2 also supplies a directory
containing only an `lz4` link to the CPU selector. To use it in a shell
and its child processes, run this in Bash after installing that revision.

```bash
test -x /usr/lib/myos-drift/lz4-bin/lz4 && export PATH="/usr/lib/myos-drift/lz4-bin:$PATH"
command -v lz4
```

The selected path should be `/usr/lib/myos-drift/lz4-bin/lz4`. Start a new
terminal from the desktop to return to the default. For one command use
`PATH="/usr/lib/myos-drift/lz4-bin:$PATH" your-command`. Explicit calls to
`/usr/bin/lz4`, linked libraries, boot images and system services keep the
stock implementation. No file in the package modifies the global PATH.

The entry point checks CPU support on each launch and falls back to the
installed program if it cannot launch the private build. It never retries
a command after a running compression or decompression fails. The private
build uses the same frame format and retains content checksum verification.

Run `python -B tests/lz4_cli.py` from the source checkout in a disposable
VM with the new optional package. This checks normal command lookup,
round trips, damage rejection, multiple frames and overwrite protection.

## Archive test on the optional path

Each test used a 110,489,600-byte tar archive. All three paths produced the
same 47,894,526-byte LZ4 frame and recovered the original bytes. The baseline
is the ordinary Arch command on MyOS. The opt-in path uses the same selector
and backend as the earlier 1.11.1-1 package, verified by binary hashes.
All times include startup. A batch ran the command eight times in sequence.
The table shows milliseconds per archive, median (min–max).

| Workload | MyOS stock | MyOS opt-in | CachyOS stock | MyOS time saved |
| --- | ---: | ---: | ---: | ---: |
| Decode × 1 | 67.99 (64.88–79.07) | 50.93 (47.44–57.49) | 52.33 (48.98–63.61) | 25.09% |
| Decode × 8 | 69.03 (66.01–70.30) | 52.58 (51.12–58.29) | 52.91 (51.75–55.43) | 23.82% |
| Encode × 1 | 92.72 (89.62–102.40) | 85.39 (81.88–100.72) | 85.79 (81.92–98.33) | 7.91% |
| Encode × 8 | 94.29 (91.86–96.34) | 85.27 (82.37–87.30) | 85.74 (84.18–91.00) | 9.56% |

Two VirtualBox guests ran one at a time with 2 vCPUs, 3072 MiB RAM, EFI,
VDI, two-port IntelAHCI and VBoxVGA 8 MiB with 3D off. After two warm-up
rounds we reversed VM and command order on alternate rounds. Hyperfine
ran five individual samples per command in each of ten measured rounds,
after two additional warm-ups, and a separate batch per round. We retained
all 50 individual and 10 batch times per command and OS. We used
`-1 -T2 -c` to compress and `-d -c` to decompress. Timed output went to
the null device. Separate checks compared input and output hashes.

Against stock MyOS the differences exceeded twice the larger sample
standard deviation for all four rows. Decompression met the 23.3% target.
Compression fell short of 10%. All differences between the MyOS opt-in
path and stock CachyOS were inside that margin. The same held when both
guests ran the MyOS package. This is a command-line VM result. Physical
hardware and long-term stability of the optional path remain untested.
