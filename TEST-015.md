# Drift 0.15 live preview

Based on c1f7a39 and the verified 0.14 ISO. SHA-256 for 0.15 is `f4a9f1e15acf60a05d73d37eb577e2b90556dfc06099c95e31ca67c51160a272`.

The build reused the kernel, drivers, software graphics path and live RAM policy. Safe start reads from USB. Leave it attached. The sleep option still loads the system image into memory and is outside this RAM target.

## Build and isolated tests

- 95 of 95 defaults matched. No files missing in the three Drift packages. The image check passed.
- Offline storage, Unicode, persistence and counter tests passed. The first isolated GTK test caught an invalid GLib type reference. After switching to GObject for 64-bit sizes, the updated test passed file creation, rename, transfer and overwrite protection, back and forward navigation, filtering, settings search and preferences, terminal tabs, PTY output, zoom and exit. This temporary X display had portal, audio and Glycin isolation warnings. It is separate from the live desktop.

## Ventoy 1.1.19 in VirtualBox

EFI, VMSVGA 128 MiB, 3D off, 2 vCPUs, Safe start and Balanced. Whole-system used RAM from free -m, ten one-second readings per state in one 5120 MiB session. The 0.14 values are historical from TEST-014.md. These are descriptive readings, not independent boot trials.

| State | 0.14 median MiB | 0.15 median MiB | 0.15 min–max MiB |
|---|---:|---:|---:|
| Desktop idle | 748 | 759.5 | 757–765 |
| Terminal open | 784 | 796 | 796–797 |

- Idle samples — 760, 760, 759, 759, 758, 757, 757, 765, 765, 765.
- Terminal — 796, 797, 796, 796, 796, 796, 796, 796, 796, 796.
- One reading with Files, Settings, Notes, Tasks, Pulse and two Terminal windows was 957 MiB. The earlier candidate exposed one shared suite.py identity. The final desktop showed separate IDs and dock icons for Notes, Tasks and Pulse.
- A second boot with 2048 MiB assigned showed 725 MiB used and 1213 MiB available with Files, Settings and Terminal. No swap. Both boots had empty failed-unit lists at inspection. The smaller VM reported active Niri, shell, policy agent, network helper, theme, PipeWire and WirePlumber. Four portal interfaces answered. No TypeError, ReferenceError or SyntaxError in the shell log at inspection.
- Checked launcher categories, multiword search, launching Files and Settings, and dock state. The candidate logged a Bluetooth service warning and Qt portal registration warning. Bluetooth hardware was unavailable. Mouse gestures, every device, sustained load, installation, real hardware and long-term reliability remain unverified. The readings do not guarantee a RAM ceiling for arbitrary apps.
