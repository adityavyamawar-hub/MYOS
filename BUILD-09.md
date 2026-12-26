# Archived 0.9 build notes
this is my new linux kernel based distros ,used arch os.

## MyOS Drift Live 0.9

Drift is a live Arch Linux desktop built with Niri and Quickshell. This repository contains the desktop source, live image profile and test notes. Building the ISO requires the prepared lab environment described below.

[Live USB guide](LIVE-USE.md) · [Test results](TESTING.md) · [Known issues](BUGS.md)

Press **Super + U** for Access & languages or **Super + Alt + S** for Orca after reaching the desktop. See the live guide for keyboard navigation, contrast, text size, motion and multilingual typing.

Run `drift-qa smoke` on a clean live desktop for a local screenshot and service checks. The desktop test log describes the opt-in recovery test. `build-live` automates a fresh lab build. `repack-09` is specific to the 0.8 base and takes the previous source directory at 62a1037, the verified 0.8 ISO and a new work directory. It reuses the original kernel and initramfs. Use a fresh build for package or boot changes.

## Build in MyOS-D2-lab

Use the isolated lab with its tested Quickshell runtime, Archiso 92, rsvg-convert, the D3 base session and its public wallpaper. Check that the build has room for a 2.7 GB ISO and a separate temporary staging area. Run as root from a fresh directory inside the lab. Never aim these tools at a physical disk.

```sh
src=/var/lib/myos-live/fix-02
bash "$src/make-profile" profile
mkarchiso -v -w "$PWD/work" -o "$PWD/out" "$PWD/profile"
cp work/iso/myos/pkglist.x86_64.txt out/
bash "$src/check-image" work out profile
```

The build is tied to the provisioned lab. Package versions and timestamps can change on a new build. The package manifest identifies the tested image. The live profile explicitly installs public files and leaves the installed guest configuration alone.

## Design

Drift keeps the Niri compositor and the Quickshell process separate. The bar receives Niri workspace events. The session tray and alerts use D-Bus. Alerts keep at most 50 non-transient entries in the running shell. History clears at sign-out or shell restart. Network status responds to route changes. Networks are listed through Quickshell.Networking, backed by NetworkManager. Pairing uses BlueZ and Blueman. Playback uses PipeWire and WirePlumber. Hardware keys update volume or brightness and bring up an on-screen indicator. A deactivated control means the corresponding device was not found.

Safe start bypasses SDDM and boots directly to the non-admin live account with no user password. Graphical login is separate. It skips the tty1 autologin, runs passwd on the local tty for drift, then starts SDDM with the Drift session. No static login credential is shipped. This path uses swaylock with PAM for the Wayland session lock and swayidle to request locking after 300 seconds or before sleep. It requests monitor power-off after 600 seconds. Some displays and nested sessions may ignore monitor power requests.

The app dock and launcher are Drift QML. Third-party GUI apps are reused per the roadmap, including Firefox, Thunar, FeatherPad, Foot, Ristretto, Evince, GNOME Calculator, GNOME Software, File Roller, Xfce Task Manager and pavucontrol. The Arch Flatpak package supplies a Flathub remote. No system updater or general sudo access was added. An account without administrative privileges may be unable to install system-wide apps. The live write limit is 1 GiB, on demand, in memory. Large Flatpak runtimes or app installs may exceed it. This image is intended for testing and has no installer or Secure Boot signature.

## Shared appearance

Drift reads the light or dark preference from the desktop settings portal and the underlying GNOME interface setting. The session starts drift-theme before the shell. It writes a palette to the live account, updates GTK 3 and 4 themes, the Qt 6 Fusion palette through qt6ct and the Foot configuration. A change of mode can be made in Appearance or via Super + Shift + D. Matugen derives the default accent from the bundled wallpaper. Three other seeds are included. The Quickshell components share Tint, spacing, rounding, motion and Adwaita Sans. The Firefox home page and offline Electron guide use an adaptive stylesheet. The sign-in screen retains its own dark palette before a user is signed in.

Applications have final control of their content. Close and reopen the editor after saving documents to apply its page color. The running Foot terminals and Niri focus ring now follow mode changes. Websites may use their own colors. This live environment has no installer.

## Test record

- [How to use the live image and record the D3 week](LIVE-USE.md)
- [Session and desktop tests](TESTING.md)
- [Known bugs and follow-up](BUGS.md)
- [Package versions](pkglist.x86_64.txt)

The tested image is `myos-drift-live-0.9-x86_64.iso` checked at `15bd90f` with 714 packages. Size 2,645,000,192 bytes. SHA-256 follows.

```text
de84c5445770f448be1681098afd82a969170c9baac56444fb9b746aebb7c3ea
```

Keep this version separate from the installed desktop. The `myos.login=1` switch is a live media option, and passwords are deliberately temporary. Never copy the live console or password setup into an installed system. Do not treat a live screen lock as disk encryption or physical access protection.

## Capture helpers

The private binaries under compat are built from the checked sources shipped next to them. The distribution packages remain installed. The portal is selected by a systemd user drop-in. The recorder is selected by drift-capture. The helpers do not bypass browser permission or source selection.

Upstreams are emersion/xdg-desktop-portal-wlr v0.8.4 and ammen99/wf-recorder v0.6.0, with Arch's ffmpeg-9.patch. The two upstream license files are included in the ISO. Source checks and the exact build commands and changes are in build-capture. To rebuild in the lab, supply the build SDK root with GCC, G++, Wayland tools, protocol XML and libinih, and the staged Arch root with FFmpeg headers and libraries. Use the matching development files for PipeWire, libdrm, Wayland, GBM and systemd in the lab.

```sh
mkdir -p check-compat
bash build-capture compat "$sdk" "$work/x86_64/airootfs" check-compat
```
