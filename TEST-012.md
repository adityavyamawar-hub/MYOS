# Drift 0.12 • Validation record

Image SHA-256 `e8a2a57e9abb60b7b96245a50ad681af2a94de5c8e809a56138c27c051effd6c` built from the 0.11 base. The disposable VM used EFI, 2 virtual CPUs, 3 GiB memory, 128 MiB VMSVGA graphics, 3D off and a new blank 20 GiB SATA disk. Tested with a virtual USB running Ventoy 1.1.19 in normal mode.

## Build and live session

- Built myos-drift, myos-drift-settings and the new myos-drift-apps packages. Offline package checks found 200, 77 and 16 files respectively, none missing. Live package queries warned that remote core and extra sync databases were absent. No network update was attempted.
- Storage checks passed in the lab using isolated test data. These covered new and updated notes, Unicode, reopening a database, task completion and reversal, missing-row handling, integrity checks and CPU, memory and disk counters.
- Safe start reached Studio. Used Afterglow, opened Notes, typed two notes, saved and searched for text in the body. Created three tasks and marked one complete. Pulse showed changing counters, switched from dark to light while running, and displayed Resume when paused.
- Imported a PNG through the wallpaper chooser. Confirmed the per-user image was created. The compositor check reported no missing panels. Live smoke passed with 95/95 default associations.

## Installed VM

From Ventoy, selected the VirtualBox installer. The blank 20 GiB VDI passed its checks. Detached the virtual USB after shutdown and booted from disk. Graphical sign-in, Studio and the Balanced preset with Afterglow worked. Saved two notes and three tasks, completed one task and pinned Drift Notes. The smoke check passed and both system and user failed-unit lists were empty.

Rebooted from disk, signed in again and verified the Notes pin and user data returned. SQLite read-only integrity checks returned ok for both databases. Both note bodies and the task completion flag persisted. The session smoke and compositor checks passed again.

## Limits

No claim of exhaustive testing or long-term stability. The independent D9 walkthrough, pointer drag and auto-hide interactions, hardware GPU and multiple displays, physical USB, update and rollback, sleep and extended stress tests remain open. The static site is included in source and is not hosted. No replacement compositor was needed for these changes. Glass reuses GTK and provides original components, not a standalone graphics or input stack. The installer remains restricted to a fresh VirtualBox guest. Live USB changes expire on shutdown.
