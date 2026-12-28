# Verify a full update and rollback in Drift

Use a fresh disposable VirtualBox guest with only one new blank dynamic VDI.
Never run the installer on a physical machine. See [SNAPSHOTS.md](SNAPSHOTS.md)
for boot design and recovery. The checks below do not initiate an update or
a rollback. Put both `tests/snapshots` and `tests/upgrade-state` from the
same checkout in a folder under the test account's home directory.

## 1. Before the update

Install using EFI, detach the ISO, then sign in to Drift from the virtual
disk. Run these in a terminal as the ordinary desktop user. Keep baseline
values outside the guest as well. Use a fresh directory for each run.

```bash
sudo -v
sudo pacman -Dk
pacman -Q | sha256sum
uname -r
df -h / /boot
findmnt -no FSROOT -M /home
```

Record the 64-character hash of the sorted package/version listing printed
by pacman. It covers versions, not each installed file. Check that the test
is using the separate home subvolume. Verify the available host space before
accepting the upgrade. Keep room for package downloads, newly written blocks,
the old Btrfs blocks and boot copies. The VDI's virtual capacity is not a
host quota.

## 2. Full upgrade

Keep the default pacman hook directories. Passing only a custom --hookdir
can omit the local snapshot hooks. Check /etc/pacman.d/hooks for both
00-drift-pre.hook and zz-drift-post.hook before proceeding.

Run `sudo pacman -Syu` and inspect the proposed download and installed sizes.
After it finishes, record its exit status immediately with `echo "$?"`.
Read the hook output too. Require both read-only snapshots with the same
19-digit transaction number, a published boot entry, the normal boot default
and no pending transaction before declaring success.

If downloading fails before the transaction starts, verify the package
listing is unchanged and retry the complete command on a working connection.
Keep signature checks on. For an interrupted transaction or post-hook error,
follow the recovery instructions instead of discarding the pending marker.

Create a unique test marker under the test user's home directory after the
snapshot and save its digest separately. Reboot normally. Check graphical
login, then run the following from the checkout with the transaction ID and
original digest substituted.

```bash
bash tests/upgrade-state TRANSACTION updated ORIGINAL_PACKAGE_LIST_SHA256
```

## 3. Recover and repeat

Reboot, open the systemd-boot menu with Space and choose **Previous system**.
Log in and run the following from the restored desktop.

```bash
bash tests/upgrade-state TRANSACTION restored ORIGINAL_PACKAGE_LIST_SHA256
```

Compare the home marker with its saved digest. Record `findmnt -no FSROOT -M /`.
Reboot without selecting an entry. Require the same writable recovery root,
the same marker and another successful restored check. Check both system and
user services. If the guest uses multiple kernels, customized mount paths or
other bootloaders, this test does not apply.

## CPU package files on the EFI partition

The original 0.18 live image has an empty /boot inside SquashFS. The kernel
and initramfs are regenerated on install, but the separate package-owned CPU
images were missing. Check as root because the ESP uses umask 0077.

```bash
sudo pacman -Qk amd-ucode intel-ucode
```

On an affected Drift VM with both packages installed, include both packages
in a full signed update. Verify sufficient space and the pre-update recovery
entry first. Review the proposed changes before confirming.

```bash
sudo pacman -Syu amd-ucode intel-ucode
sudo pacman -Qk amd-ucode intel-ucode
```

This repairs those package files on the installed system. It cannot add
missing files retroactively to older snapshots. After booting any older
snapshot, check the packages again. Do not remove the CPU firmware hook
from mkinitcpio or add duplicate initrd lines to the boot entries.

## Release qualification

Use a full build with build-live. Repacking the older pinned image skips
package installation, including the image staging hook. Before testing
the new ISO, check the two staged images and the hook with check-image.
Verify a clean install has zero missing files before network access and
that the staging hook and directory are gone on the installed root.
Record both file hashes with sudo sha256sum /boot/amd-ucode.img /boot/intel-ucode.img before an
update and compare again after recovery. A successful test on older media
alone cannot qualify the new installer.
