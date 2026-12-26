# Drift 0.13 • Build and test record

SHA-256 `df7a2778a4a60c31e1601678e6f6ab54878d61589d4c606531e77c3a5463b9b6`. Based on 0.12. Tested with a disposable VirtualBox EFI guest, 2 vCPUs, 3072 MiB RAM, VMSVGA, 128 MiB graphics memory, 3D off, a fresh 20 GiB SATA disk and Ventoy 1.1.19 on a virtual USB drive. No physical disk installation.

## Build

- Reused the shared GTK Glass components. Added VTE 0.84.3-1 for GTK 3, vte-common 0.84.3-1 and simdutf 9.3.3-1 from signed Arch packages. Foot, Thunar and the existing settings panel remain available.
- First isolated run exposed a VTE child setup argument error. Corrected it before creating the ISO. The automated test in a temporary X display passed folder creation, file creation, rename, copy, overwrite refusal, settings writes, tab creation, real shell input/output in a selected directory, zoom and shell exit. Xvfb was used in the test overlay only.
- Niri configuration and image checks passed. The three local package checks counted 200 desktop files, 77 settings files and 26 app files, none missing.

## Live session

- Ventoy normal mode and Safe start opened Studio. Selected Balanced and Afterglow. Opened Drift Terminal, created sample data, ran two tabbed shells with the shortcut and exited each shell.
- Opened Files, browsed to Documents, copied a file into a subdirectory, renamed it, created a folder and moved the copy there. Cancelled the Trash confirmation. A byte comparison with the original passed.
- Opened Settings, enabled hidden items and changed terminal font size to 14. Reopened Files and saw hidden items. Verified both preference values. The display check reported the session output size and scale. Smoke passed with 95/95 associations.

## Installed system

Booted the same image via Ventoy and used the VirtualBox installer. Disconnected the virtual USB after shutdown. Signed in through SDDM and completed Studio. Changed file visibility and terminal font, created MyOS Projects in Files and opened Thunar, Foot and the original settings panel using the fallback shortcuts. Rebooted, signed in again and checked both preferences and the test folder using the new terminal. Smoke passed before and after reboot, including 95/95 associations and no failed system or user units.

## Remaining checks

The D9 walkthrough still needs an independent first-time user. The website source is included and has no public deployment. D10 remains conditional under the roadmap. Niri is still the compositor. No physical multi-display, power, GPU or USB results are claimed. D11 builds on GTK and VTE. The three new windows are original Drift applications, with device actions delegated to the existing controls.

The tab strip can truncate similar shell titles. Files uses synchronous local listings, private single-item operations and the Thunar fallback for recursive copies and advanced operations. Tested Trash cancellation only. Dragging dock items, automatic pointer reveal, permission and device combinations, long-term stability, update rollback, 100 restarts and a 24-hour soak were not verified in this run.
