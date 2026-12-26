# Drift 0.18 · North Point apps

The build uses 8e7b03c and the verified 0.17 image as its base. No kernel or service tuning. Existing GTK and VTE libraries, no new always-on process. The store uses Gio desktop entries and delegates online work to GNOME Software. Its online view retains GNOME's own styling.

ISO SHA-256 `16320f180fdb113e61c795d1a82324bd355af0a847a69257349c75e9fca8f8cc`

Checks in MyOS-D2-lab included test-apps.py, package file lists, 95/95 desktop defaults and check-image including comparison of installed application code. The first test image emitted a VTE multiline search warning despite returning matches. The final image passes PCRE2_MULTILINE explicitly and updates store matches synchronously.

VirtualBox EFI, VMSVGA 128 MiB, 3D off, 2 CPUs, 2048 MiB, no installed disk. Ventoy 1.1.19 normal mode, Safe start directly from virtual USB.

## Live results

test-tools.py exited 0 without the previous VTE warning. Covered file creation, rename, Unicode, overwrite refusal, navigation, filtering, preferences, settings search, categories and empty store results, two working shell tabs, text search, output, zoom and exit. Also opened Drift Files from store search and verified Ctrl+Shift+F highlighted a match. Online search for calculator returned results. GNOME Software reported an unavailable fwupd plugin. Firmware updates are unavailable through that plugin. No installation or update attempted.

RAM is the used column of free -m in MiB. Ten samples one second apart per state, one Safe start boot, no swap. Zero failed system or user units during the four-app check and after online search.

| State | Median | Range | Samples |
| --- | ---: | --- | --- |
| Idle | 639 | 637–639 | 637 637 637 639 639 639 639 639 639 639 |
| Terminal | 647 | 646–656 | 655 656 656 646 646 646 647 647 647 647 |
| Terminal, Settings, Files, Drift App Store | 769 | 753–770 | 768 769 769 769 770 770 770 770 753 754 |

With the online backend, Drift Store and two terminals open, a separate spot check showed 1153 MiB. The previous 0.17 boot showed 608 idle and 638 with Terminal. These are separate boots, not a controlled regression benchmark. Results meet the requested memory target in these states. Physical USB and laptop compatibility, long-term stability, pressure, reboot and rollback gates remain unverified.
