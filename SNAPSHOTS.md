# Drift recovery on an EFI VirtualBox installation

Scope: new, empty 16–32 GiB virtual SATA disks only. Never convert an
existing install. Leave the live Safe start, firewall, authentication and
graphics policies unchanged. A Btrfs snapshot shares blocks with the source.
It cannot replace a backup on another device.

## Layout and boot

Keep the first 1 GiB FAT32 EFI system partition at /boot. Use the remaining
partition for Btrfs. Mount sibling subvolumes @ at /, @home at /home, @log at
/var/log, @pkg at /var/cache/pacman/pkg and @snapshots at /.snapshots (root
only). Keep /usr, /etc and /var/lib/pacman on the system root. Keep the top
level unmounted except for maintenance. Use UUIDs and named subvolumes.
A restored root has its own unique subvolume name and matching fstab.

Keep systemd-boot. Each selectable system gets its own versioned directory
on the ESP with a kernel, initramfs, normal and software graphics entries.
Keep rw, quiet, myos.login=1 and myos.graphics=auto or software. Include
the root UUID and exact subvolume in both entries. The unversioned files
maintained by Arch are staging files. Do not point menu entries at them.
Check module release, boot file hashes and initramfs before publishing.
Keep a copy inside each read-only root for offline reconstruction.

## Updates and retention

Serialize operations. Before an installed-system pacman transaction, verify
mounts and free space on both filesystems, snapshot the root read-only,
make a writable standby from it, and publish its recovery boot files.
Abort the package transaction if protection fails. Clear only the copied
pacman lock in the inactive clone. Never remove a lock on the running root.
After successful package changes run after the standard kernel hooks,
verify boot files, take a read-only post snapshot and publish the current
system. A failed post hook cannot cancel already installed packages.
Keep the previous menu entry available through an interrupted update.
Bound history and boot copies. Clean only managed old read-only snapshots,
unchanged unused standby copies and unreferenced managed boot files.
Never automatically delete a previously used or broken system root.

## Recovery

* In systemd-boot choose the previous system (software graphics if needed).
  It runs a writable clone. Make the selected recovery system persistent,
  verify / and /home, reboot and check the same root is still selected.
* If the menu fails, boot the matching live ISO in the same EFI VM. Use
  the dedicated recovery path, check the disk identity, select a saved
  pre or post snapshot and confirm. Recreate a writable root, boot files
  and loader from the saved system. Leave the old root intact. Power off,
  remove the ISO and boot the disk. No partitioning during recovery.
* Do not use the installer on real hardware. If the ESP filesystem itself
  is destroyed or Btrfs will not mount, stop and recover from backup.

## Risks and tests

FAT32 and Btrfs have no common atomic commit. Power loss may require live
recovery. Running services can have application data in flight. Shared
/home may contain newer settings or keyring passwords than restored /etc.
Recheck passwords, firewall rules and security fixes after a rollback.
Multiple retained broken roots consume space and require manual review.
No promise of recovery from physical disk failure or hostile disk contents.

Use a brand new disposable 20 GiB dynamic SATA VDI, EFI, two vCPUs,
3072 MiB RAM and VMSVGA. Verify blank disk guards, install, boot and
create a hashed home marker. Verify sudo, Niri, nftables and keyring.
Exercise a refused pre hook and a real signed package transaction. Check
both snapshots, break the test desktop, observe failure, recover through
the boot menu and reboot. Verify kernel, modules, package database, marker,
failed units and authentication. Then repeat recovery using the ISO.
Check retention and preserve broken roots. Record actual failures,
untested cases, screenshots and peak storage. Stop before 10 GB of new use.
