# MyOS Drift live-session checks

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

## Drift Live 0.6 and roadmap D4–D5

The test target was a temporary EFI VirtualBox VM booting through Ventoy 1.1.19 from a virtual USB disk. Two vCPUs, VMSVGA with 128 MiB, 3D off, NAT and a null audio backend. No installed system disk. The build VM was off. The public SHA-256 is in README.md. The live session is disposable.

| Check | Observed on the 0.6 release candidate |
| --- | --- |
| Default Safe start, 3072 MiB | Direct password-free desktop, status running, four portal interfaces, sleep blocked, zero failed units. |
| Graphical login, 3072 MiB | Temporary password, SDDM, Super + L, unlock, confirmed drift user and sleep blocked. No failed system or user units. |
| Protected RAM session, 6144 MiB | Set a disposable password, sign in, suspend twice using drift-control sleep, wake with the lock visible, unlock, log out, sign back in. Linux showed 2 successes and 0 failures. USB wake was slower on the second cycle. The Firefox binary read back with the same checksum both times. Wired networking reconnected. |
| Legacy X11 | One pair of eyes with no second fragment. Journal confirmed the bridge exited before Niri. No matching panic, broken pipe or duplicate lock failure. |
| Firefox local sharing | Both WebRTC peers in one browser. The receiver displayed an upright preview at 1280 × 800 with 83 decoded frames at capture. Opened the local Drift home page through the file dialog. |
| Capture and scale | PNG in Pictures/Screenshots. FFprobe identified H.264 at 1024 × 768 and FFmpeg decoded the whole short clip. Set scale to 1.25 and let it return to 1.0 without confirming. |
| Controls | Tested opt-in clipboard with sample text, notifications, 45% virtual volume, power-saver and balanced. No physical audio was routed. |
| D5 | At 80% scale, tiled Thunar, FeatherPad and Firefox together with Drift in both modes. Reopened FeatherPad for page colors. Super + Shift + D updated the shell, Firefox, GTK and the Electron guide. The portal reported light. Tested the Iris accent and searched for screen in the guide. The guide logged a GPU warning in the software VM and rendered both modes. |

For a hardware pass, connect to Wi-Fi, pair and play through Bluetooth headphones, test the microphone, screen brightness and battery, attach another display, and verify native graphics. Recheck wake only with saved work and RAM login. Longer use, full graphics support, the live store's install path and application-specific theme overrides remain outside these checks.

## 0.7 release checks

Use a separate live-account session and test only on disposable media. Keep a copy of documents outside the live overlay. Start with the login tests above. Use Super + I followed by 9 to inspect Default apps. In a clean account first run the following without changing any preferences.

```sh
drift-defaults check
drift-defaults list
xdg-mime query default application/pdf
```

Expect 95 out of 95 matches, 13 configurable categories, and org.gnome.Evince.desktop for PDFs. In the test account switch PDF handling to Firefox. Recheck with xdg-mime, return it to Document Viewer, then rerun the first command. A deliberate override makes the distribution comparison report a mismatch until it is restored. Check file contents separately from type registration.

- **Staged image.** Used a disposable overlay and a new account named visitor created from /etc/skel. Both GIO and xdg-mime matched 95 of 95 defaults. Setting Firefox for PDF and restoring Evince worked. The helper rejected mpv for plain text. Launches in a nested Niri test opened a folder, text, JPEG, PDF, ZIP, MP4, DOCX, XLSX and PPTX in the expected apps. The shortcut sheet opened in Evince. The temporary account and samples were outside the shipped filesystem.
- **Network.** Two mac80211_hwsim radios in an isolated environment, hostapd, WPA2, NetworkManager and DHCP. The virtual client obtained 192.0.2.14 using nmcli. Drift showed the connected network. Manual pairing with a physical Bluetooth headset and the path for entering a real Wi-Fi password remain unverified.
- **Final ISO.** SHA-256 in README matched after mounting the virtual Ventoy partition read-only and again after exporting. Internal SHA-512 passed. All regular files read successfully. The image's manifest, control, verification, defaults and theme helpers, changed QML files and three MIME maps matched the source or manifest in this tree. The root and drift password fields were locked. No visitor account, authorized_keys, test key or SSH host private key was found.
- **VirtualBox, UEFI, Ventoy 1.1.19, normal mode.** Two vCPUs, VMSVGA with 128 MiB, no 3D and no installed disk. Both 3 GiB modes and the 6 GiB RAM mode booted. The checks showed zero failed system and user units.
- **Safe start.** Verified the launcher, settings, defaults, printable PDF, Foot, task manager, Software search, mpv playback in Sound & media and virtual output routing both ways. Saved a screenshot and decoded a 1024 × 768 H.264 clip. Scaling timed out from 125% to 100%. Foot, Drift and the searchable Electron guide followed the theme. Sleep was blocked.
- **RAM login + sleep.** One successful suspend, zero failed, locked resume, connected network, local Firefox WebRTC call with 51 decoded frames at 1280 × 800, browser file picker, logout and second login. The X11 bridge stopped before Niri. At 80% scale the two screenshots include Thunar, FeatherPad and Firefox alongside Drift. Reopened the empty editor to refresh its page.
- **Graphical login.** Sign-in, notification, changing the PDF association to Firefox with the helper, checking the change in the panel, restoring Document Viewer, manual lock and unlock passed. The session checked at 95 of 95 again. Sleep was blocked.
- **Limits.** No legacy BIOS boot, real hardware, external call, physical USB, exhaustive format decoding, application installation, update/rollback, endurance or performance comparison was completed in this pass. See BUGS.md.

## Drift Live 0.8 verification

Tested the final image from a virtual USB using Ventoy 1.1.19 in normal mode, UEFI, VirtualBox VMSVGA 128 MiB, 3D off, two vCPUs, virtual audio output and no installed system disk.

- Safe start at 3 GiB opened the password-free desktop. A screenshot was written and an MKV recording decoded without error. An unconfirmed 125% scale reverted to 100%. No failed system or user units were listed.
- Graphical login at 3 GiB passed manual lock and unlock with 95/95 defaults and zero failed units.
- RAM login at 6 GiB accepted a temporary password. Suspend returned to a locked session. After unlock the kernel showed one successful suspend and zero failures. Wired networking was connected. Logout returned to SDDM. The second sign-in showed one Fcitx process and zero failed system or user units.
- D4 Firefox shared a 1280 × 800 screen between local peers. The receiver showed 83 decoded frames at capture. The Firefox file chooser opened the local home page. No external call was made.
- D5 Thunar, FeatherPad, Firefox and Drift were captured side by side in light and dark modes. The editor was reopened for its document background.
- D6 The image check covered 44 apps and the live session matched 95/95 associations in Safe start and after signing back in. This checks selected handlers, not every codec or content variant.
- D7 From Super + U, use Tab, Space and Alt shortcuts to change text size, motion, world layouts, direction and contrast. The practice field displayed नमस्ते سلام 你好 with Hindi and Arabic layouts and Chinese Pinyin. After resetting layouts, Files created a folder named Keyboard test using only the keyboard.
- D7 With Orca enabled via Super + Alt + S, Files opened the shortcuts PDF by keyboard. AT-SPI reported focus in Document View. The output monitor recorded 18.58 seconds with mean volume −19 dB. This confirms focus events and non-silent output. A human still needs to assess speech clarity and usability without the display.

## Drift 0.9 live image

Source 15bd90f. The lab used the signed packages already in 0.8, a read-only base and an overlay for profile changes. Version 0.9 contains 714 packages. The package list did not change. Booted from a temporary virtual USB in Ventoy 1.1.19 normal mode, UEFI Safe start, 2 vCPUs, 3072 MiB, VMSVGA 128 MiB, 3D off.

| Check | Observed |
| --- | --- |
| Shell killed with SIGKILL | 20/20 returned with the same Niri PID and terminal window ID and PID |
| Recovery time | 1.194–3.630 s, median 3.4835 s including retry delay and polling |
| Login to bar and dock | 2.63846 s, one sample from logind session creation |
| Memory after 5 min idle following recovery and frame tests | 660.5 MiB, one scheduled reading of MemTotal minus MemAvailable |
| GTK callback interval | 17.543–21.283 ms for run medians, median 18.92325 ms |
| 95th percentile callback interval | 24.898–29.830 ms, median 26.6335 ms |
| Smoke test before and after recovery | Nonblank screenshot, 95/95 handlers, bar and dock, session services, zero failed units |
| Migration | Preserved valid 0.8 preferences, backed up malformed data, guarded future versions |

Each GTK run discarded 30 warm-up frames and recorded 300 intervals. Two warm-up runs preceded the ten recorded runs. This measures callback timing in a moving GTK window. A physical display could present frames at different times. Proposed regression limits for this VM are 800 MiB idle, 4 s to layers, 25 ms median callback interval, 35 ms median of p95s, and 20 recoveries with no lost test windows within 5 s each. These initial budgets need repeated boot data before use as release gates.

D4 audio routing moved three streams from sink 49 to virtual sink 109. Scaling rolled back from 125% to 100%. The local Firefox share received 80 decoded frames at capture. Firefox opened a local PDF via the picker. D5 light and dark screenshots included Thunar, FeatherPad, Firefox and Drift. The editor was reopened to refresh its document color. D6 the build checked 45 executable paths and the desktop verified 95 associations. D7 keyboard input produced नमस्ते سلام 你好, contrast and mirroring switched, AT-SPI registered document focus and the session monitor captured 18.58 s of audio at −19.8 dB mean with Orca running. Human speech assessment and hardware checks remain open.

Run `test-migration` in the lab. On a new live desktop, use `drift-qa smoke`, `drift-qa frames` and `drift-qa memory`. To reproduce recovery, open a terminal in a disposable VirtualBox live session, close private work and run `drift-qa recover-in-test-vm`. It forcibly stops the main shell process twenty times. Run smoke again. The private runtime directory `$XDG_RUNTIME_DIR/drift-quality` holds checks.jsonl, the latest screenshot and frame intervals. The service journal records restart reasons. Smoke captures the whole display and overwrites its previous screenshot. Save results before shutdown if needed. The separate desktop-probe script runs without Niri and supports login, memory and frames.

## D8 desktop comparison

The comparison uses one disposable lab clone with 2 vCPUs, 3 GiB, VMSVGA at 128 MiB and 3D off. The comparison guest shares libraries and installed packages across separate user accounts. This differs from the live USB. The login probe measures from creation of the graphical logind session to the first frame callback of a GTK app launched by XDG autostart. This endpoint differs from Drift's own time to bar and dock. The clock excludes time entering a password. Desktop animations, memory caches and background services can vary. Avoid interpreting a single login as a speed ranking.

Software graphics, 1280 × 800, SDDM, Plasma 6.8.4, GNOME Shell 51.2, COSMIC session 1.12.0 and Drift 0.9 on Niri 26.04. This tests desktop sessions with a shared set of apps, not complete distributions. The test accounts were disposable. Corrected initial account folder permissions before the runs. GNOME's IBus service failed intermittently when the global Fcitx startup was present. Only the GNOME benchmark account used its own input service without Fcitx. Discarded the first four trial rounds for all desktops. Rounds 5–6 were warm-ups. Rounds 7–16 are ten timed runs per desktop in alternating forward and reverse order. No failed user services appeared in the timed status checks.

| Desktop | Login ms | Early memory MiB | GTK callback ms | GTK p95 ms |
| --- | --- | --- | --- | --- |
| Drift | 1566 (1432–3431) | 721.55 (709.8–749.0) | 19.35 (16.55–35.20) | 27.67 (20.04–60.84) |
| Plasma | 2758 (2290–5807) | 995.5 (976.8–1016.1) | 17.36 (14.72–19.54) | 29.35 (27.95–34.01) |
| GNOME | 2343 (1881–4580) | 681.0 (669.2–702.4) | 8.52 (7.45–11.62) | 26.31 (17.35–28.31) |
| COSMIC | 2763 (2131–4138) | 1079.7 (1074.5–1093.6) | 38.90 (33.14–45.04) | 49.29 (36.84–85.66) |

Cells give medians (minimum–maximum). Early memory follows the login probe by about 10 seconds. GTK callbacks can occur faster than the physical refresh rate. One Drift run had a 60.84 ms p95, above the provisional 35 ms target for a typical run. The medians alone do not prove a speed advantage under the twice-spread rule. Full-ISO Safe start uses a different resolution and service set.

After the timed runs, started one session per desktop, allowed 20 seconds for setup, waited five more minutes with no test app open, then ran desktop-probe memory. One observation each, in MiB of system memory used (MemTotal minus MemAvailable).

| Drift | Plasma | GNOME | COSMIC |
| --- | --- | --- | --- |
| 778.4 | 1232.9 | 694.8 | 1199.7 |

[All rounds including warm-ups](desktop-09.csv). Install desktop-probe as an executable in the comparison guest. Use `desktop-probe login` as an XDG autostart entry in each account. Once the result appears in ~/.desktop-results.jsonl, wait 10 s, then use `systemd-run --user --wait --pipe /usr/local/bin/desktop-probe memory` and repeat with `frames`. Stop the display manager and terminate only the disposable test account between runs. Retain both the raw results and any failures.

These tests give no evidence of a universal performance lead. The VM does not provide real Wi-Fi, Bluetooth headphones, microphone, battery or multiple physical monitors. A separate direct ISO boot at 3 GiB passed graphical login, manual lock, unlock, screenshot capture, MKV decoding and the smoke test. At 6 GiB, direct virtual DVD RAM login reached the desktop but suspend failed at the kernel task-freeze stage (errno -16). A console switch allowed one unlock, and the second attempt stalled. Powered off that diskless test VM. Retested the identical ISO from a virtual Ventoy USB with xHCI enabled and the virtual DVD removed. Both sleep cycles returned to a locked screen and unlocked. The first required a second password entry. The kernel reported 2 successful suspends and 0 failures. Networking and smoke checks passed again. Boot medium and controller both changed, so the specific cause is unresolved. Extended soak, update rollback, real USB boot, human screen-reader testing, all third-party themes and exhaustive keyboard navigation remain open.
