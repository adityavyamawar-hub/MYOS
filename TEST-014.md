# Drift 0.14 • Live USB memory and desktop checks

## Minimum desktop architecture

- Archiso mounts the compressed system from the USB. Changes live in a temporary writable layer. Keep the drive connected and save work elsewhere. First opening an app can take longer on slow flash storage. RAM login with sleep still copies the image on purpose.
- Niri manages windows, input and workspaces on Wayland. Safe start hosts Niri in Cage for software graphics. Only this nested path needs to suppress the outer pointer. Niri keeps its own Adwaita cursor and session apps use their existing theme.
- One Quickshell process provides the panel, tray, dock, calendar, notifications and launcher. Running-app state comes from Niri events. No additional polling service. Exact application identifiers matter, so a pin whose identifier differs from the window may still launch instead of focusing.
- NetworkManager, audio, portals, the input method and accessibility tools remain separate from the shell. GTK apps and VTE open on demand. No kernel, security, swap or filesystem tuning.
- Design references were [DankMaterialShell's shell entry](https://github.com/AvengeMedia/DankMaterialShell/blob/master/quickshell/shell.qml), [Cage seat handling](https://github.com/cage-kiosk/cage/blob/v0.3.1/seat.c) and [Niri's nested backend](https://github.com/niri-wm/niri/blob/v26.04/src/backend/winit.rs). The new SVGs are drawn for Drift. No external desktop or package repository added.

## Reproduction

Boot UEFI Ventoy 1.1.19 in normal mode, select Safe start and Balanced. Compare the used column from `free -m` across ten one-second readings with and without Drift Terminal. Check `cat /proc/cmdline` and `du -sh /run/archiso/copytoram`. On 0.14 Safe start this directory can be absent. This is a whole-system footprint check, not ten independent boots or a speed benchmark.

0.13 on a virtual DVD used a median 729 MiB idle and 763.5 MiB with Terminal open. Via USB the same image mounted a 2.4 GiB copy in tmpfs. The shipped Archiso hook automatically copies on eligible non-optical media when available memory exceeds the image size by more than 2 GiB and the image is below 4 GiB. This explains the virtual USB result. The physical laptop was not instrumented.

The app tests passed in an isolated temporary X display with the live base and the new app sources. The test environment warned about Glycin isolation and fallback portals. Xvfb was kept out of the live image. Package file checks found zero missing files and 95/95 defaults matched.

## Ventoy comparison

Same disposable VirtualBox VM with 2 vCPUs, 5120 MiB RAM, EFI, VMSVGA 128 MiB, 3D off and the same virtual USB drive, one image at a time. Values in MiB, median (min–max), 10 readings per cell.

| State | 0.13 | 0.14 |
|---|---:|---:|
| Desktop | 3108 (3108–3108) | 748 (741–748) |
| Terminal open | 3131 (3120–3131) | 784 (781–784) |

0.14 had no copytoram directory, no failed system or user units at the check and one text cursor over Terminal. Files, Settings, Terminal, first-run Studio and the calendar rendered. The active marks under Files and Terminal appeared. Settings on the dock opens the shell controls, distinct from the Settings app. No separate RAM benefit is attributed to the visual changes. No new comparison with CachyOS.

The readings are from one sampled session per version, with the old terminal series restarted after a keyboard input collision. These are short smoke checks. Physical USB speed, hardware graphics, installation, suspend, extended stability and every dock interaction remain unverified on this release.

SHA-256 `0b4b1232d1527aade5c1460edee2633066c4af436c1f781b68ce637737d72570`.

Separate low-memory check with 2048 MiB assigned and the same CPU and display settings. Safe start reached the desktop and opened Files, Settings and Terminal together. A single reading showed 710 MiB used, 1228 MiB available and no swap. Both failed-unit lists were empty. This was the lowest tested configuration, not a hardware minimum or guarantee for browser use.
