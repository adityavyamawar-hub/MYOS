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
