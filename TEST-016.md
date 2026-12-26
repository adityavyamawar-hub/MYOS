# North Point • MyOS Drift 0.16

The wallpaper is an original landscape made of vector paths. The packaged build runs north-point.py through librsvg to produce one 2560 × 1440 PNG. No rendering loop or extra daemon runs at login. Eleven original symbols use the coastal palette. Third-party apps retain their own branding. A narrower top bar, smaller gaps and lighter window outlines leave more room for applications.

The first run no longer opens the preset editor. Press Super + P to change pictures or restore your preferred layout. The calendar opens on request, including above windows. The standalone website was left alone. No new external service, subscription or runtime dependency is required. No credits spent.

The build used the verified 0.15 image and source at 9eca736. All 95 defaults matched. Package checks found no missing Drift files. The existing storage, GTK and VTE tests passed in isolation, including history, filtering, settings, tabs, PTY and exit. As in the previous build, the isolated test display reported limited portal and image isolation support.

## First candidate checks before light icon adjustment

SHA-256 `4bb7a1d20ada0624d8412acfc32f11e8e8e3aa6b3e7b6d401da10b55f9a434b3`. Ventoy 1.1.19 normal mode, Safe start, EFI VirtualBox, 2 CPUs, VMSVGA with 128 MiB, 3D off. Checked at 1024 × 768. Both lighthouse and sun remained visible. The live desktop opened directly, with no first-run setup blocking it. Opened Studio and viewed the wallpaper choices, opened the launcher, searched and launched Files, opened Settings and Terminal. The calendar opened on top of Terminal via the shell's home action, the right arrow advanced a month and Escape dismissed it.

Whole-system used RAM in MiB from free -m with 5120 MiB allocated. Ten consecutive one-second samples per state from a single boot. No speed or cross-release claim.

| State | Median | Min | Max |
| --- | ---: | ---: | ---: |
| Idle | 747 | 744 | 750 |
| Terminal | 765 | 765 | 767 |

Idle readings were 750, 749, 749, 748, 745, 745, 744, 744, 747, 747. Terminal showed 767 then nine readings of 765. With Files, Settings and Terminal together a single reading showed 860 MiB. System and user failed-unit lists were empty.

In a separate 2048 MiB VM boot, three open apps used 716 MiB in a spot reading and the failed-unit lists were empty. The light theme exposed insufficient contrast in Apps and Overview. The final build adds separate light-mode assets for Apps, Overview and Editor.

## Final ISO

SHA-256 `3b65d54a4b984591e5f8982b112f717fb52bf53efc2e4c92bda69fca9827e6a2`. Retested the final image through the same Ventoy USB in the 2048 MiB VM. Verified the dark desktop, light mode icon contrast, launcher and multiple windows. No copy of the root image in RAM. No failed user or system services at inspection.

- Whole-system RAM, ten half-second readings per state in a single boot. Idle median 639 MiB (614–640), Terminal median 636.5 MiB (636–637). Background activity and reclaim can change these numbers. The smaller second reading does not mean that opening Terminal saves memory.
- Idle readings were 640, 640, 640, 640, 640, 638, 638, 637, 614, 614. Terminal readings were five at 636 and five at 637.
- After switching to light mode, Files, Settings and Terminal together used 733 MiB in one sample. 1206 MiB remained available and no swap was configured.

No physical machine, installed upgrade, long soak, high-resolution display or sustained load test. No guarantee of a RAM ceiling for other workloads.
