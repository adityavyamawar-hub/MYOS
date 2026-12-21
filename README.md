# MyOS Drift Live 0.2

The 0.1 image could reach graphical.target and leave a black screen when Niri skipped a software-only EGL renderer. This change affects the live image only. The lab's installed session is unchanged. The ISO includes a live-only drop-in for niri.service, a display supervisor and two recovery options.

Automatic graphics tries the native session first. The supervisor holds readiness until niri msg -j outputs reports an active mode with a mapped output. If IPC opens but the display stays empty for five seconds, the supervisor stops that child and launches a full-screen Niri window on Cage with the Pixman renderer. Mesa uses software rendering and the Qt scene graph uses its software backend. The supervisor exports the inner Wayland socket before starting Drift. Software graphics selects this path directly. Basic display adds nomodeset. Super shortcuts are preserved in both modes. Older X11 apps are outside this Wayland preview. Cage logged that it could not create its optional XWayland server. No hardware or long-term usage claims.

To build on the configured MyOS-D2-lab guest, run in a new directory as root with archiso 92 installed, the tested D3 lab runtime present, and these make-profile and live-graphics files alongside each other.

```sh
bash /var/lib/myos-live/fix-02/make-profile profile
mkarchiso -v -w "$PWD/work" -o "$PWD/out" "$PWD/profile"
sha256sum out/*.iso
```

The tested artifact is myos-drift-live-0.2-x86_64.iso with SHA-256 12acc08a9e45d282c2faab300ecfc13792a5a2158994dcf89d0106a8cb2e618b. The 349-package manifest accompanies the image in out3. Each of these VirtualBox tests reached the desktop with two virtual CPUs, 2560 MiB RAM, 128 MiB video RAM, and zero failed user and system units.

- UEFI VMSVGA, automatic graphics, 3D off. Software fallback, 1280 × 800. Tested Super+Enter, Studio, the launcher and FeatherPad.
- UEFI VMSVGA, automatic graphics, 3D on. Native display, 1280 × 800.
- UEFI VMSVGA, basic display, 3D off. Software display, 1024 × 768.
- UEFI VMSVGA, forced software, 3D off, USB transport with empty DVD drive. Niri and Drift active.
- Legacy BIOS VBoxVGA, automatic graphics, 3D off. Software fallback, 1024 × 768.

To diagnose a live boot, open Foot with Super+Enter. Run systemctl --user show-environment | grep MYOS_GRAPHICS and journalctl --user -u niri -b. The retry needs a functioning kernel and seat. It cannot detect every driver hang or a monitor that is reported active but remains black.
