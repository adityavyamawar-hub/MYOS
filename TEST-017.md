# Drift 0.17 · North Point

Built from 0606c97 and its pinned 0.16 live image in MyOS-D2-lab. Same kernel, authentication providers and boot modes. No added background daemon. Lock artwork composed when building the image. Package file checks found no missing files, 95/95 defaults matched, Niri config validated, test-apps.py and check-image passed.

Tested the SHA-256 below via Ventoy 1.1.19 in normal mode on a virtual USB disk in an EFI VirtualBox VM, 2 processors, 2048 MiB RAM, VMSVGA 128 MiB, 3D off.

`c78fc61c475fe57b36f4a4c96c03f9a212741c54e198504b0c188b59c819b950`

- Graphical login at 1280×800. Set a temporary password, rejected a wrong password and signed in successfully. Locked in dark mode, rejected an incorrect password, unlocked. Switched via Quick settings to light and locked and unlocked again. A critical message sent while locked was hidden in the lock screenshot and present in history after unlock.
- Super+A then Ctrl+D enabled quiet mode. A normal alert stayed in history without a popup. A critical alert appeared and was marked urgent. Super+N reset the badge. Ctrl+D and Ctrl+Delete in history disabled quiet mode and emptied the list. Tab and Right changed displayed volume from 40 to 45 percent.
- Safe start at 1024×768 reached the desktop without a password. Super+L explained how to start a protected session.
- Zero failed system and user units on both boots. Graphical login after unlock with Terminal open used 742 MiB in one reading.

## Safe start RAM

Ten one-second samples of the used column from free -m after a four-second settling period per state in a single boot. No swap. No user journal error entries on Safe start.

| State | Median MiB | Range MiB | Samples MiB |
| --- | ---: | --- | --- |
| Idle | 608 | 608–609 | 608 608 608 608 608 608 609 609 609 609 |
| Drift Terminal | 638 | 635–640 | 635 635 635 636 638 638 638 640 640 640 |

Short functional tests only. Physical USB boot, actual audio playback, Wi-Fi, Bluetooth, backlight, installed upgrades, long soak, memory pressure and repeated reboot gates remain unverified. These readings do not establish a speed or stability improvement over another release.
