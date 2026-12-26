# Drift 0.11 • VM verification

Release SHA-256 `2c886bcd268f0cee7ad827892462922121800f3ad28c83b6fe5c53e496bd99db`. The local branch was built from c24e734 and the pinned 0.9 live base with repack-011 staging. The test drive used Ventoy 1.1.19 from the upstream GitHub release, with archive SHA-256 7eaa775fc5ecaef75ee81b5f0e98c976560db8e1d4032190ea8d70144da1e4a9.

## Live session

VirtualBox EFI, 2 virtual CPUs, 3072 MiB RAM, VMSVGA 128 MiB, 3D off. No existing user disks. Passed build-time validation and both local package file checks (200 desktop, 77 settings, zero missing).

- Ventoy normal mode → Safe start → Studio opened without a password. Applied Studio preset and Afterglow. Top dock, bottom bar and wallpaper accent were visible.
- Super + D opened the new editor. Searched Calculator, pinned it, removed it, pinned again and moved it earlier by keyboard. Verified its app icon between Settings and Power on the left.
- Changed to a small right-side auto-hide dock. Verified the folded edge handle and configuration. Hid the dock entirely, reopened the editor by keyboard and reset it. The labeled bottom dock returned.
- Display check reported an active winit output with a Wayland session, four workspaces and the expected layers. The X11 xeyes window rendered. Desktop smoke passed with the left dock, auto-hide and hidden dock including 95/95 defaults. No physical monitor or GPU results are inferred from nested software graphics.

## Install rehearsal

The VM rebooted into Ventoy and used the guarded VirtualBox installation option on a fresh 20 GiB SATA VDI. After installation powered off, the virtual USB was disconnected. SDDM accepted the new password, Studio opened, and the left dock with Calculator before Power was configured. Smoke, package checks and 95/95 default file associations passed. There were zero failed system and user units. Pacman warned about missing sync databases for core and extra during local file checks. This is an offline image, and updating was not tested.

After a disk reboot and second login, Afterglow, the wallpaper accent, top bar, left dock and Calculator order persisted without a wizard. The lock screen correctly asked for the Drift password. Unlock and another smoke test passed.

## What still needs verification

- The authoring agent performed the rehearsal. D9's independent install by a stranger is outstanding. The static site is in docs/index.html and has no public hosting configured.
- D10 is a conditional roadmap item. See [the Niri decision](D10.md). No replacement compositor was built.
- Keyboard reordering was tested. Pointer dragging, launch from a newly pinned icon, right-click, pointer reveal, long-list scrolling, arbitrary picture import, accessibility combinations and multi-monitor operation still need hands-on testing. No claim of exhaustive stability, physical USB results, a 100-boot loop or 24-hour soak.
- This is a preview for a live USB or isolated VM. The account on the installed test system remains unprivileged. The installer does not target physical disks.
