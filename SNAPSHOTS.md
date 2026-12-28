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

## Operator instructions for this branch

In the installed EFI menu, press Space during startup if needed, then
choose **MyOS Drift - Previous system** or its software recovery entry.
This selects the last pre-transaction standby. A successful
drift-promote.service run makes that writable root the new normal entry.
The entries can share a content-addressed kernel and initramfs directory
when the exact boot artifacts are identical. Only the latest pre snapshot
has a dedicated standby. Older snapshots are available through live media.
This is manual selection. A hang does not trigger automatic failover.

From the live ISO choose **VirtualBox install (blank) or recover Drift**.
The test image built from the previous ISO still labels this menu entry
**Install in VirtualBox (blank disk only)**. A disk with sda2 is sent only
to recovery. Confirm the displayed disk and UUIDs. If you see a request to
type INSTALL, cancel. Enter the desired snapshot number (latest first),
then RECOVER. Selection is checked before writable mounting. After shutdown,
detach the ISO and boot the disk. A missing, misidentified or unmountable
ESP or an unrecognized root needs separate repair. Use only trusted media
and a trusted VM disk. Back up important files separately.

Inspect the mounted system with these commands.

    findmnt -no SOURCE,FSROOT /
    findmnt -no SOURCE,FSROOT /home
    sudo btrfs subvolume list /
    sudo ls -la /.snapshots
    sudo bootctl list
    sudo pacman -Dk
    systemctl --failed
    systemctl --user --failed

The hook pair covers installed-system package transactions including
removals. Keep at most three read-only pre and three post snapshots after
successful cleanup, plus the standby and every used root. Checksum-protected
boot archives remain in those system snapshots. The normal entries reference
the active root. A temporary failed post step leaves package changes on that
root. In that case choose Previous system before further package changes.
If the ESP is unmounted, read-only or short on room, allow no package changes.
The pre check reserves three boot image sets at the current size (at least
64 MiB each), plus 64 MiB, and requires 768 MiB free on Btrfs. These are
minimum margins, not guarantees for unusually large transactions. Snapshots
can retain sensitive system configuration. Keep /.snapshots private.
Never delete a root just because it is not the one currently mounted.

## Repeating the VM check

Use the signed tree package on a fresh offline test VM, or a similarly
small signed package confirmed absent. In a Drift terminal save a home
file, check the login keyring via tests/keyring and run tests/snapshots.
With both the package file and its signature available, use pacman -U.
After installation change the home file again and record its new digest.
Check the pre and post records and the previous entry. On the disposable
VDI only, add an SDDM drop-in with a failing ExecStartPre, restart SDDM
and verify failure from a VT. Recover through Previous system, log in,
run tests/snapshots, compare the digest and verify the package is absent.
Reboot without any menu selection and repeat. From the live ISO restore
the corresponding post record and verify the package returns, the new
home digest still matches and the original failed root is still present.

## Kernel update and interrupted transaction recovery

Before pacman writes packages, select Previous system as the on-disk
default. Keep it selected until the verified post image and its normal
entries are durable. A stale pending record blocks another transaction.
If the machine restarts in that interval, let Previous system boot or
select it manually. A firmware override or manual selection can bypass
the disk default. This cannot detect a bad update that finished normally.
In that case select Previous system yourself.

On promotion, keep the selected writable system, republish its boot
files, and create another independent rescue copy from the same immutable
source. Live recovery uses the selected snapshot for both new roots.
Only clear the interrupted transaction after the recovered entries are
durable. If promotion fails, avoid package changes and use live recovery.
Do not delete pending records by hand. Recovery leaves all used roots
available for inspection. Automatic pruning skips unrecognized snapshots,
including older snapshots without ownership records.

Test a signed linux upgrade, boot the new version and verify the running
kernel against pacman, modules, initramfs and both boot entries. Break the
disposable desktop, recover the old version by menu, then use live recovery
to return to the saved new version. Verify a later home edit and keyring
on both sides. Exercise the interrupted path separately by stopping after
preparation, refusing a second pre and checking the next default boot.

### Standalone CPU package images

A full image build stages amd-ucode.img and intel-ucode.img in the live
filesystem before Archiso clears /boot. The installer checks both before
partitioning a blank disk, copies them to the private EFI partition,
compares the results and removes the installer-only copies and hook.
Recovery of an existing disk does not depend on this staging directory.

The archive records each present standalone image by digest alongside
the kernel and initramfs. Recovery verifies recorded images before writing
the EFI staging files. Boot entries still load only the kernel and the
initramfs containing early microcode. Legacy manifests have no standalone
image hashes. In that case the corresponding EFI files are left alone
and may be newer than the restored package database. Follow the checks in
[UPGRADE-TEST.md](UPGRADE-TEST.md) after recovering an older installation.
