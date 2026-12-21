# Drift D3 test log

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
