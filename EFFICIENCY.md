# Drift 0.18 · Efficient live preview

This update changes how Drift Files searches large folders. It still reads file
metadata when you open a folder or refresh. The previous version kept a Python
list as well as a GTK list and added matching rows back to the visible list on
every search. The new version builds the GTK list once, uses a
[filtered view](https://docs.gtk.org/gtk3/class.TreeModelFilter.html) to select
rows and preserves the selected column with a
[sortable view](https://docs.gtk.org/gtk3/class.TreeModelSort.html).
Clearing the search restores the full list. There is no background index,
on-disk cache or extra service. No system packages were removed.

## What improved

The median time for 11 filter changes fell 92% on MyOS. Opening the folder
showed no reliable difference. Peak memory for the tested process fell about
3.58 MiB. The same improvement also worked on CachyOS. With both running
the updated app, CachyOS had a lower median time but the difference was
within the noise threshold. MyOS used 0.57 MiB less peak memory for this job.
The original app already used slightly less on MyOS, so this small difference
cannot be attributed to the change.

These are measurements of the Drift Files model on two command-line guests.
They do not compare two complete desktops or test CachyOS's default file
manager. The graphical window was tested separately on the live MyOS ISO.

### Median and range over 10 measured samples

| Metric | MyOS before | MyOS after | CachyOS before | CachyOS after |
| --- | ---: | ---: | ---: | ---: |
| Create window model and read folder, ms | 155.47 (151.83–187.23) | 156.74 (151.02–170.92) | 147.54 (137.56–179.96) | 142.09 (136.12–164.93) |
| 11 filter changes, ms | 985.35 (974.71–1069.33) | 77.71 (76.63–92.00) | 921.29 (855.10–1011.41) | 74.99 (71.48–80.92) |
| Process wall time, ms | 1308.04 (1294.83–1441.97) | 405.23 (398.79–470.57) | 1239.55 (1156.35–1393.59) | 378.34 (365.49–447.09) |
| Process CPU time, ms | 1296.03 (1277.64–1417.56) | 398.11 (392.09–458.78) | 1222.10 (1141.30–1384.90) | 371.44 (361.46–442.75) |
| Peak resident memory, MiB | 64.13 (63.92–64.46) | 60.55 (60.14–60.93) | 64.94 (64.70–65.21) | 61.12 (60.98–61.57) |

Each VirtualBox guest had 2 virtual CPUs, 3 GiB of RAM, EFI, a VDI on an
Intel AHCI controller with two ports and VBoxVGA with 8 MiB of video RAM and
3D off. Only one ran at a time. MyOS used Linux 7.3.9-arch1-1 and CachyOS
used 7.3.9-1-cachyos. Both used Python 3.14.10 and hyperfine 2.0.0 with
their respective distributions' builds. The temporary tests loaded the same
Drift code and GTK 3 library from the live system via a loopback Broadway
display. The timed window stayed unmapped. Screen drawing, typing delays
and physical disk speed are outside these timings.

The folder contained 4,096 generated files on tmpfs. Both systems ran the
same sequence of partial names, missing text, extensions and clears. Each
round checked the selected name and number of results. We alternated both
guest order and app order, discarded two warm-up rounds and retained ten.
Each run used a fresh process. Some rounds followed a guest restart.
The threshold for a difference was twice the larger sample standard deviation
of the two series. This is a project rule of thumb.
Raw runs, checks and scripts are in the separate report ZIP.

## Live desktop RAM

The same ISO booted directly and through Ventoy 1.1.19 in normal mode.
On virtual Ventoy, Safe start used 2 vCPUs, 3 GiB RAM and VBoxVGA with
128 MiB of video RAM, 3D off and a 1024 × 768 software display. No swap
was used. The idle probe ran after five minutes with no open windows.
Every row represents ten one-second samples on one boot.

| Open apps | Minimum MiB | Median MiB | Maximum MiB |
| --- | ---: | ---: | ---: |
| Idle desktop | 673.9 | 673.9 | 674.0 |
| Drift Terminal | 711.8 | 718.4 | 718.4 |
| Four Drift apps | 829.2 | 829.3 | 829.9 |
| Seven Drift apps | 902.3 | 908.1 | 910.5 |
| Seven plus Firefox and Writer | 1497.4 | 1501.0 | 1503.6 |

The first four apps were Terminal, Settings on its Niri page, Files showing
`/usr/bin` and Store. The next three were Tasks, Notes and Pulse. Firefox
showed the local Drift guide offline and Writer had a blank document.
No failed system or user services were listed. The user journal showed no
errors. Access to the full system journal was limited. The older image's idle
memory was not retested, so there is no claim of an idle RAM improvement.

## Try it

Verify the [ISO checksum](SHA256SUMS). Copy the Efficient ISO onto an existing
Ventoy drive. Choose normal mode and **Safe start**, then keep the USB connected.
The RAM login option copies the image into memory and is unsuitable for this
memory target. The guided installer remains restricted to a blank VirtualBox disk.

The live ISO contains optional checks. No check runs at startup. In a fresh
graphical live session, run these in a terminal.

```sh
cd /run/archiso/bootmnt/myos/checks
python -B files_search.py
python -B desktop_ram.py
pacman -Qkk myos-drift-apps
```

The search test uses a temporary directory and default preferences. The RAM
probe samples the system once a second for ten seconds using total minus
available memory, as in [free](https://man7.org/linux/man-pages/man1/free.1.html).
It returns a nonzero status if any sample reaches 2,000,000,000 bytes. The check
covers the sampled workload. A browser, large documents or a different
display can use much more memory.

## Packaging and limits

The base is the Guided 0.18 ISO from commit `0a8d37c`. This is an incremental
image build. The kernel and initramfs are unchanged. The older offline
application package lagged behind the live Settings, Terminal and launcher
files and omitted the desktop editor. The rebuilt `myos-drift-apps 0.18-2`
contains the current live files plus the Files change. Both the offline
package index and the local pacman database were updated. Do not apply this
live image as an in-place package upgrade to an existing installation.

The release remains a preview. Installation, upgrade and rollback, 100 reboots,
30 minutes of memory pressure, the 24-hour soak and physical USB boot have
not been revalidated on this build.
