# MyOS Drift 0.18 • Guided preview

## Try the live desktop on your computer

1. Use the Guided ISO and matching SHA-256 file. In the folder containing both files run
   `sha256sum -c myos-drift-guided-0.18-x86_64.iso.sha256`. Continue only if it reports OK.
2. If your USB already runs Ventoy, copy the whole ISO file to its data partition.
   Do not extract it. Eject the USB cleanly.
3. Use the computer's one-time boot menu. Select the USB, the Guided ISO, normal mode and
   **Safe start**. Leave the USB plugged in until the computer has shut down.
4. The live account signs in automatically and changes normally disappear at shutdown.
   The setup service is inactive in Safe start. Physical installation is unavailable.

## Install in VirtualBox

Create a new Linux VM with EFI, 2 CPUs, 3072 MiB RAM and 128 MiB video memory.
Use a new, empty, dynamically allocated SATA VDI (16–32 GiB) at port 0.
Never attach a physical disk, a raw-device mapping or a data disk.
Attach the ISO as the optical disk at port 1. No network connection is needed.

Choose **Install MyOS (VirtualBox only)**. Use Continue and Back or Alt+Right and Escape.
Review the entries before starting.

- **Region** sets the system locale, time zone and initial desktop keyboard. Type a city
  and select a full zone name such as Asia/Kolkata. Setup, login and unlock use US English.
- **Disk** lists eligible SATA volumes by device name, serial and size. All space on the
  selected drive is allocated. A 1 GiB FAT32 EFI partition holds the boot files. Btrfs
  separates system, personal files, logs, cached packages and recovery snapshots.
- **Account** sets your display name, username, computer name and password. Use at least
  ten printable US keyboard characters without a colon. The new account can run sudo
  with its password. There is no default installed password.
- **Review** shows your choices. Check the serial and type exactly what the screen asks.
  Selecting Install starts a full zero check. Any nonzero data stops installation.
  Do not interrupt copying or boot image generation.
- **Finish** shuts down the VM on request. Detach the ISO and boot from the virtual disk.
  Sign in with the account you created.

## If something fails

No disk available? Check EFI and the virtual SATA controller. Power down and attach a new
blank VDI. Do not wipe an existing disk to make it appear. If the installer stops after
partitioning, keep the disk for diagnosis and use another blank test disk to retry.
The installer does not resize partitions, encrypt disks or install beside another OS.

To recover an existing **Drift VM**, attach its disk as the first SATA drive and choose
**Recover Drift (VirtualBox only)**. Recovery uses the existing snapshot checks and
requires a separate confirmation. See [snapshot recovery](SNAPSHOTS.md).
