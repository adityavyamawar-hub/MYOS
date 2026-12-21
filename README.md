# MyOS Drift Live 0.5

## Build in MyOS-D2-lab

Use the isolated lab with its tested Quickshell runtime, Archiso 92, rsvg-convert, the D3 base session and its public wallpaper. Check that the build has room for a 1.7 GB ISO and a separate temporary staging area. Run as root from a fresh directory inside the lab. Never aim these tools at a physical disk.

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

## Test record

- [How to use the live image and record the D3 week](LIVE-USE.md)
- [Session and desktop tests](TESTING.md)
- [Known bugs and follow-up](BUGS.md)
- [Package versions](pkglist.x86_64.txt)

The tested image is `myos-drift-live-0.5-x86_64.iso` from the source at `1e21bb1` with 590 packages. Size 1,707,556,864 bytes. SHA-256 follows.

```text
c986b39ceaaa0b99410587dc2cc8e0499d804cb8c5b8a8d3e27fb0cc32176cb9
```

Keep this version separate from the installed desktop. The `myos.login=1` switch is a live media option, and passwords are deliberately temporary. Never copy the live console or password setup into an installed system. Do not treat a live screen lock as disk encryption or physical access protection.

## Capture helpers

The private binaries under compat are built from the checked sources shipped next to them. The distribution packages remain installed. The portal is selected by a systemd user drop-in. The recorder is selected by drift-capture. The helpers do not bypass browser permission or source selection.

Upstreams are emersion/xdg-desktop-portal-wlr v0.8.4 and ammen99/wf-recorder v0.6.0, with Arch's ffmpeg-9.patch. The two upstream license files are included in the ISO. Source checks and the exact build commands and changes are in build-capture. To rebuild in the lab, supply the build SDK root with GCC, G++, Wayland tools, protocol XML and libinih, and the staged Arch root with FFmpeg headers and libraries. Use the matching development files for PipeWire, libdrm, Wayland, GBM and systemd in the lab.

```sh
mkdir -p check-compat
bash build-capture compat "$sdk" "$work/x86_64/airootfs" check-compat
```
