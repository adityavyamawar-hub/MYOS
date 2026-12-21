# MyOS 0.4 live-session checks

Use a clean virtual USB with Ventoy and the ISO named in the test report. Never type an existing password into this test. Test in a separate VM without a writable system disk.

## Graphical login

1. Boot the Graphical login entry. Verify that the password prompt is on tty1 and no letters are echoed. Choose a disposable password twice. The SDDM screen must appear.
2. Enter the password for drift. Check for the bar, dock, wallpaper, clock and welcome card. Run the following in the test session.

```sh
whoami
systemctl is-active sddm
systemctl --user is-active drift-idle drift-network drift-polkit niri myos-drift-shell
pgrep -af '[l]ive-login' || echo "No direct console login"
systemctl --failed --no-pager
systemctl --user --failed --no-pager
```

3. Press Super + L. Check the lock screen and unlock with the temporary password. Sign out using Super + Shift + E and confirm. Expect the sign-in screen, never a console menu or an unresponsive cursor.
4. Sign in again, recheck both failed-unit lists, then inspect the user journal. Some service managers clear failed states on session entry. Inspect visible errors even when both lists are empty.
5. Leave the session untouched for at least five minutes. Verify the lock appears and unlock again before rebooting.

## Safe start

1. Reboot to the Safe start entry. The desktop must open without a password prompt. Super + L should give guidance about Graphical login without locking.
2. Open Apps, search for Calculator and activate it. Open a folder, browser and terminal. Verify the selected workspace changes when switching with Super + 2 and Super + 1.
3. Open Control center. Confirm the virtual wired interface is listed and absent Wi-Fi, Bluetooth and brightness devices are reported honestly. Check the volume on a virtual sound output with `wpctl get-volume @DEFAULT_AUDIO_SINK@`. Adjust it and verify the reported level changes.
4. Send an alert with `notify-send "Drift" "Notification test"` and check both the popup and history. Clear the history and check again.
5. In Foot restart only the shell with `systemctl --user restart myos-drift-shell`. The bar must return and the terminal must stay open. Inspect both failed-unit lists. Check the power dialog before shutting down.

Run the D3 diary and the hardware checklist separately. These are functional checks. They cannot establish the reliability of a daily desktop.

## Drift Live 0.5 and roadmap D4

This is a live preview with a partial D4 pass. The VM evidence is for the ISO with SHA-256 c986b39ceaaa0b99410587dc2cc8e0499d804cb8c5b8a8d3e27fb0cc32176cb9. Two vCPUs, 3072 MiB RAM, EFI, VMSVGA, 128 MiB video RAM, 3D disabled. The VM started from a virtual USB drive with Ventoy 1.1.19 in normal mode and no installed system disk.

| Check | Result |
| --- | --- |
| Safe start | Reached the 1024 × 768 desktop without a password. Wired networking came up. No simulated Wi-Fi or Bluetooth adapter was presented as a real one. |
| Authentication | A harmless pkexec request opened the graphical polkit agent. Cancelled without elevating. |
| Firefox | Opened the wallpaper from the file dialog. A local two-peer WebRTC call asked for Firefox permission and a separate screen selection. The receiving preview was upright at 1024 × 768. The frame counter rose from 78 to 267 and new audio controls appeared on the receiving side. No remote caller or microphone. |
| Capture | Screenshot saved in Pictures/Screenshots. Recorded video in Videos decoded as 1024 × 768 H.264. Portal versions were 4 for file selection, 2 for screenshot, 2 for settings and 4 for ScreenCast. Portal screenshot version alone does not prove a separate app requested a screenshot. |
| Media | Firefox appeared in Sound & media. The transport changed from Playing to Paused with a media key. Volume read 45% after a volume-up key. No physical speakers or microphone tested. |
| Clipboard | Restored older text. A marked-sensitive sample did not appear. Clearing and disabling produced an empty list. |
| Display and appearance | Changed from 100% to 125% via keyboard navigation. Confirm prompt appeared and timed out back to 100%. App preference changed from dark (1) to light (2) and back. |
| Keyboard and power | Switched from US to UK via shortcut and restored US. Balanced → power-saver → balanced. CanSuspend returned no on the release image. |
| Shell | Restarted Quickshell with a terminal open. Bar and dock recovered. Notification reached the popup and history. Both failed-unit lists were empty. |
| Graphical login | Rebooted into the password prompt. Signed in as drift, started text history and recording, locked and unlocked. History cleared and recording stopped. Logged out to SDDM and signed in again at 1280 × 800 with zero failed units. |
| Old apps | xeyes opened in Safe start and after graphical re-login. The first graphical logout logged one xwayland-satellite broken pipe. See BUGS.md. |

A local call tests the sharing path, not a conferencing provider. The D4 hardware checklist still needs Wi-Fi sign-in, Bluetooth headset pairing and playback, real microphone and battery behavior, brightness, multiple displays and safe sleep and wake. No week of daily use, long soak, install, update, rollback or real hardware reliability result is claimed.
