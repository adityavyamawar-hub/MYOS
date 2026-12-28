# Drift 0.18 build inputs

The rootfs tree supplies the session, logout helper, SDDM files, wallpaper,
shell unit, desktop entries, icon and foot settings. Source files were verified
against the 0.18 administrator image before editing.

The external dependency is the MyOS build of Quickshell v0.3.2 and its matching
Qt modules. The manifest pins every file copied into the image. Use the lab's
/opt/drift/qs or recover the exact runtime from a verified 0.18 SquashFS
(myos/x86_64/airootfs.sfs from the ISO) into an empty directory:

    unsquashfs -d extracted airootfs.sfs opt/drift/qs
    export DRIFT_QS_ROOT="$PWD/extracted/opt/drift/qs"
    manifest="$PWD/quickshell-0.3.2.sha256"
    (cd "$DRIFT_QS_ROOT" && sha256sum -c "$manifest")

The manifest is a binary dependency lock, not a source rebuild of Quickshell.

## Drift 0.18 on VirtualBox with 3D off

Use a new EFI VM with **VBoxVGA**, 128 MB of video memory, 3D off and
two SATA ports. This is the legacy, software-rendered test profile. It
does not provide accelerated graphics or imply a fix for a laptop GPU.
The supplied helper creates a new powered-off VM with an empty dynamic
20 GiB virtual disk. Run it in a lab with enough free space. It does not
install the system, change existing VMs or cap actual disk allocation.

```bash
bash tests/create-drift-vm /absolute/path/to/drift.iso DriftTest
```

Use the VirtualBox installer entry only in the new disposable VM. After
installation eject the optical disc and boot from disk. On a physical USB
choose Safe start for compatibility. Do not use the VM installer on hardware.

The VMSVGA adapter exposed a VMware device to Linux under VirtualBox.
vmwgfx reported an unsupported hypervisor. VBoxSVGA loaded vboxvideo but
logged failures enabling VBVA and reading mode hints on this test machine.
VBoxVGA ran vboxvideo without those errors on both tested kernel versions.
The adapter is a VM setting. Replacing the ISO cannot switch the adapter
on an existing VM. Keep 3D off with this legacy adapter.

Check the actual display from a terminal in the desktop session.

```bash
drift-display-check
cat "$XDG_RUNTIME_DIR/drift-display.log"
sudo journalctl -b -k -p warning --no-pager
```

The checker identifies kernel display drivers separately from the active
Niri outputs. With 3D off, a software session after an unsuccessful native
attempt is expected. The guest still tries the native path in automatic
mode. No driver is blacklisted and log levels are unchanged.

### What remains visible

The error-level graphics entries cleared on VBoxVGA with 3D off. This is
not a warning-free driver. Both kernels reported a DRM damage-clips warning
in vboxvideo. A one-boot trial using nomodeset replaced it with a warning
about framebuffer-only output and lost modesetting, so it was not retained.
The [kernel check](https://github.com/torvalds/linux/blob/master/drivers/gpu/drm/drm_plane.c#L1607-L1612)
is inside DRM. Keep the warning visible when testing kernel updates.
The separate live Safe start still uses the firmware framebuffer.
