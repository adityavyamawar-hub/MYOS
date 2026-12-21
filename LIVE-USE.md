## MyOS Drift Live 0.4

### First boot

1. Keep your working 0.3 ISO as a fallback. Copy the 0.4 ISO to the data partition on your existing Ventoy drive. Eject safely.
2. Start the new ISO, choose **Boot in normal mode** and then **Safe start**. This is a temporary password-free desktop. The software renderer can reduce resolution or performance. Use **Software graphics** to try the normal kernel display driver without GPU acceleration.
3. For screen lock and sign-in, choose **Graphical login** at boot. Choose a new temporary password at the console. Type it twice even though no characters appear, then use it to sign in as `drift`. It expires at shutdown. The screen locks after five minutes of inactivity. The root account remains locked. Use a different password from any of your real accounts.
4. This is a live session. Save files to another drive before powering off. Installed apps, downloads, credentials and settings in the live overlay do not persist.

### Finding things

| Action | Mouse | Keyboard |
| --- | --- | --- |
| Search apps | Apps on the dock or the Drift mark | Super + Space |
| Open controls | Settings on the dock or network status | Super + A |
| Read notifications or silence popups | Bell | Super + N |
| Switch workspaces | Home, Studio or Focus | Super + 1, 2 or 3 |
| Overview | Overview on dock | Super + Tab |
| Files, browser, terminal | Files, Firefox or Terminal | Super + E, B or Enter |
| Capture the screen | Screenshot in Settings | Print Screen |
| Hide or restore the welcome card | Click the clock | |
| Maximize or close a window | | Super + F or Super + W |
| Lock in Graphical login | Padlock in Settings | Super + L |
| Log out | Sign-out icon in Settings | Super + Shift + E |
| Shut down or restart | Power on the dock, then confirm | |

If you log out of Safe start, choose **1** in the console menu to reopen Drift. In Graphical login, logging out returns to the sign-in screen.

The Super key usually has the Windows logo. Click the Wi-Fi card for networks. Use its switch to turn the radio on or off. The Bluetooth card opens pairing controls when an adapter is present. Hardware that is missing should not appear connected. On a machine with no adjustable backlight, use the display's controls. Safe start has no password, so lock is unavailable there by design.

### D3 daily-use log

The roadmap requires a full week of basic use. Count actual days of use, not VM boots. Log the device, boot mode, steps, expected result, actual result, and any fix. Do not record passwords.

| Day | Apps, files and search | Network and devices | Notifications, audio and display | Sign-in, idle and lock | Bugs |
| --- | --- | --- | --- | --- | --- |
| 1 | | | | | |
| 2 | | | | | |
| 3 | | | | | |
| 4 | | | | | |
| 5 | | | | | |
| 6 | | | | | |
| 7 | | | | | |
