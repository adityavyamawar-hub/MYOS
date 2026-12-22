# Drift test log

## Live 0.4 candidate issues

- An early notification timer expected a JavaScript list. Fixed it to observe the Quickshell model's values. The isolated test received a real desktop notification, opened history and cleared it.
- A visibility binding depended on the welcome surface's screen while it was first created. Removed the circular binding.
- The first ISO showed checkerboards where icons were absent from the current icon theme. The new app grid uses a bundled symbol font with named mappings and a generic fallback. Common apps sort before specialist utilities.
- Files on the first ISO showed about 200 MiB of free live space after running Firefox. Raised the on-demand overlay limit from 256 MiB to 1 GiB. This is a limit on memory-backed files, not extra physical RAM.
- The first lock screen showed only a ring. Added a custom background with visible instructions for entering the password.
- The initial nested test had no NetworkManager, BlueZ or PipeWire connection. Use the booted ISO to test services.
- The store initially looked blank while refreshing. On the final ISO the Flathub index finished downloading and a search for Inkscape succeeded. The optional firmware updater plugin is not installed. Installs and updates are untested.
- After a graphical logout the second image displayed a blinking cursor. A console check showed live-login still running on tty1. SDDM starts a login shell on this terminal and the profile hook could also launch the password-free path. Guarded the hook and live-login against myos.login=1.
- The network and authentication tray helpers tried to use the display after logout. Bound them to Niri and explicitly stop them before the shell on logout. The system NetworkManager daemon is independent.

## Results from the final virtual USB

Both Safe start and Graphical login opened Drift through Ventoy 1.1.19. Manual lock, unlock, logout to SDDM, sign-in again, idle lock and recovery passed. There were zero failed user or system units at the checks. The network status reacted to disconnect and reconnect, notifications appeared and cleared, the volume changed from 40% to 45%, and the shell restarted while the terminal stayed open. Firefox opened the wallpaper from its file dialog. See the project's tests/findings.md for the screenshots.

Safe start can print a systemd import-environment deprecation warning from the packaged niri-session on logout. The session exited with status 0. The menu text covers startup failures as well as ordinary logouts. Option 1 successfully restarted the desktop.

## Follow-up

The one-week D3 trial and D4's hardware checklist remain open. Test a laptop backlight, Wi-Fi authentication, Bluetooth audio, microphone privacy, long idle, wake after suspend, multiple displays, and a browser screen-sharing call. Check for clipping and missing icons at small resolutions. No time spent in VM boot tests counts as a day of daily-driver use.

## Live 0.5

- On an early candidate, the USB root filesystem returned SquashFS read errors after suspend and resume. The virtual machine could not shut down normally. Live 0.5 disables suspend and hibernation. This is a safety restriction, not a successful sleep test.
- With no render device, the original portal crashed. The stock recorder requested a DMA-BUF version beyond the software display. Private builds avoid both faults. A later local call delivered an upside-down preview. A trace showed a Flipped180 output and one wlr frame ready event. The final helper normalizes the affected shared-memory monitor and signals the next frame. Retest with actual GPUs before release.
- At the end of one graphical session xwayland-satellite 0.8.3 logged a BrokenPipe panic while flushing events. Niri stopped and SDDM returned. The next graphical session opened xeyes with a new helper and no new user error up to that check. A small duplicate fragment appeared in the corner of xeyes. Investigate X11 application redraw and teardown on native graphics. Keep this open even with no failed units.
- The clipboard history honors sensitive flags but cannot identify every secret. Live login and file storage are temporary. The lock is for the graphical-login path only.

## 0.6 follow-up

- The USB-backed modes retain the suspend guard. The additional RAM mode checks the loop backing file, tmpfs mount, boot flags and memory before allowing suspend. The first candidate locked but timed out waiting for a live swaylock stdout pipe. A single systemd user service now waits for the compositor lock and coalesces the before-sleep request.
- XEyes left an old shaped frame in the corner after tiling. XEyes now uses a rectangular window via an X resource. The logout helper verifies the session's X11 bridge PID, executable and creation time before asking it to close. See the 0.6 results in TESTING.md.
- The Qt editor keeps separate colors for the document. Drift updates the preference and rechecks it at launch without interrupting an open document. Reopen the editor after switching. The terminal also reads its initial scheme at startup.

## 0.7 follow-up

- The settings surface refreshes the open page. Multiple join requests are guarded. New audio outputs are selected by the server name after checking that they still exist. A virtual sink exercise and an isolated virtual wireless network passed. Physical radios and Bluetooth headphones remain open.
- An existing Foot terminal now follows light and dark mode. The editor page still needs a save, close and reopen. The third-party store and office apps have their own controls. LibreOffice offers first-use dialogs.
- Image checks now follow executable links in the image root. LibreOffice's paths would otherwise be resolved against the build machine.
- GNOME Software refreshes its catalog and found Inkscape. Its optional firmware plugin library and a system-upgrade provider are absent. Store installation and updates remain unverified. The Electron guide showed a Mesa software-rendering warning and still rendered both themes. mpv printed a VDPAU backend warning during playback.
- A network-disconnection alert from suspend could still be visible just after unlocking even though the wired link was already back. Check connection state in the bar.

## 0.8 fixes and limits

Cleared stale disconnected messages on reconnect and improved keyboard focus in Connections and the tray. Added HEIF support, contrast, motion and layout options, fonts and the Access window. The first candidate started Fcitx twice. The rebuilt image uses the packaged autostart alone. The initial 3 GiB build ran out of memory during compression. Packaging succeeded at 4.5 GiB with limited compression memory using a staged overlay of the verified 0.7 image and its package database. A fresh build may differ.

Pending hardware tests include actual Wi-Fi, Bluetooth audio, microphone, multiple displays, battery, native graphics and laptop USB boot. App installation, updates, extended soak and reboot endurance are unverified. Some Qt accessibility event subscriptions and optional Bluetooth, portal or firmware components may warn or be unavailable. Orca starts inside Drift. Pre-login speech, complete keyboard and reader coverage across third-party apps, full translations and uniform website styling are outside the verified set. Mirroring applies to supported panels. The editor may require reopening after a theme change.

## 0.9 sleep caution

Use Safe start for live testing. Suspend remains disabled there. Use Graphical login for a temporary password and manual lock. RAM login is experimental. Two Ventoy VM cycles passed, but a direct virtual DVD boot failed to freeze tasks before sleep. Save work externally before testing. See TESTING.md for details.
