# MyOS Drift 0.18 • desktop preview

A Niri desktop for Arch Linux. Drift opens directly on North Point. Press **Super + P** to choose a layout or wallpaper. The Windows key is Super.

[Website source](docs/index.html) · [Compositor decision](D10.md) · [0.18 checks](TEST-018.md) · [Glass and apps](D11.md) · [Rust helper and optimized packages](packages/README.md)

**Super + D** opens [Drift Dock](LIVE-USE.md#drift-dock). Search installed apps, add pins, drag to reorder, choose an edge and apply. Press Super + D again if you hide it.

[Drift apps](D11.md) use Super + Shift + N for Notes, Super + Shift + T for Tasks and Super + Shift + M for Pulse.

[Files, Terminal and Settings](TOOLS.md) open with Super + E, Super + Enter and Super + I. Add Alt to open the previous tools.

See [the Efficient preview](EFFICIENCY.md) for the Files update, memory check and comparison with CachyOS.

## Try the live desktop

Use the 0.18 x86_64 ISO supplied with this build. Verify its SHA-256 against [SHA256SUMS](SHA256SUMS). Copy the ISO as a file to an existing Ventoy USB. From the UEFI boot menu select USB, MyOS 0.18, normal mode and **Safe start**. Leave your USB attached throughout the session. The separate RAM login option intentionally reserves space for the whole live image. Do not select Install on your laptop. Safe start signs in automatically and forgets changes at power off. To try locking in a live session choose Graphical login instead and set a temporary password.

For GPU rendering select **Automatic graphics (GPU first)**, or **Graphical login (GPU first)** for a protected session. If the screen stays blank, reboot into **Safe start**. See [graphics and diagnostics](GRAPHICS.md).

## Install in a disposable VM

1. Make a fresh VirtualBox Linux VM with EFI, 2 processors, 3072 MiB RAM, 128 MiB video memory and either VBoxVGA with 3D off or VMSVGA with 3D on. Use one new blank 20 GiB dynamic SATA VDI at port 0. Never attach a physical disk or an existing data disk.
2. Attach the Efficient or Guided ISO to the virtual optical drive. At the boot menu use the arrow keys to select **Install MyOS (VirtualBox only)**. **Safe start** opens the live desktop instead.
3. Choose the installed language, time zone and desktop keyboard. Setup, sign-in and lock screens use the US layout. Choose a virtual disk and verify its size and serial. The installer uses the entire blank disk. It does not offer dual boot or disk encryption.
4. Enter your name, login name, computer name and a new password twice. Choose Back to correct any item. On Review type the exact phrase shown for your selected disk, for example `INSTALL sda`. Choose **Install MyOS**. Leave the VM powered on until completion.
5. Choose **Shut down** when setup finishes. Remove the ISO from the virtual optical drive and boot the virtual disk. Use your chosen login and password. Root stays locked. The new account has password-protected administrator access.

See [the USB and guided setup guide](INSTALL.md) for verification, recovery and limits.

## Core preview

The Core image extends the verified GPU image. It includes the [optimized
package repository](packages/README.md) at `/opt/myos/optimized`. The original
0.18 repack below predates these packages and cannot rebuild the Core image.

## Original 0.18 lab build

Use the isolated MyOS-D2-lab environment described in [the previous build notes](BUILD-09.md). Use the pinned 0.17 source at 8e7b03c and its verified ISO. Cache the signed fakeroot package inside the lab. Run `bash repack-018 /path/to/0.17-source /path/to/0.17.iso /path/to/new-workdir`. It reuses the existing kernel and live initramfs. Do not use the older build-live script for this release.

[build-repo](build-repo) turns the staged desktop, apps and settings into separate packages using [PKGBUILD.in](PKGBUILD.in), then installs them into the image. The offline repo and generated recipes are in /opt/myos/repo. The packages are local and unsigned. Verify the ISO first. No unsigned network repository is enabled. These are image components, not a standalone installer for a generic Arch system. The lab runtime and artwork are prerequisites. The static site opens from docs/index.html in a checkout with shore.svg in its parent folder.
