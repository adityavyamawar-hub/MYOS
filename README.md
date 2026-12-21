# MyOS Drift Live 0.3

Build using the existing Archiso 92 and the installed D3 desktop on MyOS-D2-lab as root from a new, empty build directory. Keep make-profile, drift-check, live-login and live-graphics together.

```sh
bash /var/lib/myos-live/fix-02/make-profile profile
mkarchiso -v -w "$PWD/work" -o "$PWD/out" "$PWD/profile"
cp work/iso/myos/pkglist.x86_64.txt out/
sha256sum out/*.iso
```

## Live display path

The 0.2 screenshot showed systemd reached graphical.target. This only confirmed that startup jobs completed. SDDM could fail before starting Niri, so 0.2's compositor fallback might never run. The same 0.2 ISO booted via Ventoy in VirtualBox. We cannot identify which component stopped on the physical laptop.

0.3 uses getty on tty1 to log into the existing live-only drift user. PAM/logind creates a local seat and runtime directory. A guarded login script starts the D3 Wayland session, with the same unprivileged Niri and Quickshell services. The session does not need SDDM or an X server to start. Those packages are still present but no display manager is enabled. No user password is unlocked, no sshd is added and no installed desktop configuration is changed.

- Safe start, the default, selects software rendering with nomodeset. This avoids depending on graphics acceleration and can reduce resolution or speed.
- Software graphics keeps normal kernel video drivers and uses software rendering.
- Automatic graphics tries native Niri and checks for a mapped display. It falls back to Niri inside Cage with Pixman and Mesa software rendering if needed. Timeouts allow extra time for slow live media.
- Recovery console skips graphical startup. Option 1 starts software rendering. Option 2 tries automatic graphics. After logout or a failed launch, users can inspect status or retry. Run drift-check in a terminal for the most recent display events.

A hard kernel hang, a monitor incorrectly reported as working or a broken console can still prevent recovery. The image has no installer or Secure Boot signature. No physical hardware or long-term stability is certified.

## Boot checks

Image myos-drift-live-0.3-x86_64.iso, 1,310,457,856 bytes. SHA-256 7129a27900c0ee21a38720ba06965870bcdd678ee4b3e9d72f4d37a4899157e2. Verified the copy inside the virtual exFAT data partition after remounting and the copy in the project. No ISO was written to a physical disk. The manifest is unchanged from 0.2 except for linux-api-headers moving from 7.3-1 to 7.4-1. The kernel remains 7.3.9.arch1-1.

Ventoy 1.1.19 in UEFI normal mode, 1536 MiB virtual USB as only boot media, VMSVGA, 3D off, 2 vCPUs, 2560 MiB RAM, 128 MiB video memory and no network. Booted each entry once. The original 0.2 Automatic entry also succeeded once, so the laptop fault is unresolved on hardware. All four 0.3 boots reached usable Drift and showed 0 failed system and 0 failed user units.

1. Safe start at 1024 × 768. Logged out, then selected 1 and reached the desktop again.
2. Software graphics at 1280 × 800.
3. Recovery console, option 2. Automatic mode fell back to software at 1280 × 800.
4. Automatic graphics from the UEFI menu. Native graphics did not supply a usable display. The software retry worked at 1280 × 800.
