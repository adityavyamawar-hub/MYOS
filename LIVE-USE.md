## MyOS Drift Live 0.13

Open [Files, Terminal and Settings](TOOLS.md) with Super + E, Super + Enter or Super + I.
See [Drift apps](D11.md) for Notes, Tasks and Pulse. Live session data disappears on shutdown.
### First boot

Start with Safe start. For a lock screen choose Graphical login. RAM login and sleep are experimental. Suspend failed during direct DVD testing, although two virtual Ventoy cycles passed.

1. Keep your working 0.12 ISO as a fallback. Copy the 0.13 ISO to the data partition on your existing Ventoy drive. Eject safely.
2. Start the new ISO, choose **Boot in normal mode** and then **Safe start**. This is a temporary password-free desktop. The software renderer can reduce resolution or performance. Use **Software graphics** to try the normal kernel display driver without GPU acceleration.
3. For screen lock and sign-in, choose **Graphical login** at boot. Choose a new temporary password at the console. Type it twice even though no characters appear, then use it to sign in as `drift`. It expires at shutdown. The screen locks after five minutes of inactivity. The root account remains locked. Use a different password from any of your real accounts.
4. This is a live session. Save files to another drive before powering off. Installed apps, downloads, credentials and settings in the live overlay do not persist.

### Drift Studio

Use **Super + P**. Choose Balanced, Focus or Studio. Change the picture, accent, tint and corner shape. Use Next for panel placement, seconds and dock choices. Apply on the last page. Turning both panels off leaves Super + P, Super + A and Super + Space available. The desktop calendar opens Studio. Administrator access and disk installation are separate from the wizard. See [the VM guide](README.md).

### Access & languages

The Super key is usually the Windows key. Press **Super + U** on the desktop to open Access & languages. You can also open it from Apps or Settings → Keyboard. Tab and Shift + Tab move focus. Space toggles a setting. Escape closes the window. Use these shortcuts while the window has focus.

| Control | Key |
| --- | --- |
| Screen reader | Alt + R, or Super + Alt + S anywhere on the unlocked desktop |
| Large text | Alt + L |
| High contrast | Alt + H |
| Reduced motion | Alt + M |
| World keyboards | Alt + W |
| Right-to-left view | Alt + V |
| Typing practice | Alt + T |
| Configure input methods | Alt + I |
| Open Files | Alt + F |
| Reset view and layouts, keep the reader unchanged | Alt + E |

With World keyboards off, **Super + Shift + Space** cycles US, UK, German and Indian layouts. With it on, the choices are US English, Hindi (InScript), Arabic and Russian. Return to US English for the Alt letter shortcuts. To try Chinese, focus typing practice, press **Ctrl + Space**, type **nihao**, then Space to accept the candidate. Press Ctrl + Space again to return to normal input. Use Input methods for more engines. The practice field is temporary. Use a text editor to save work.

Orca runs in the desktop session. Allow time for speech to start and use an active audio output. The boot menu and the pre-login password prompt are outside this session. Enabling right-to-left view changes layout direction in Access and supported Drift panels. Text labels remain English. Save and reopen applications if font or palette changes do not apply immediately. Large text affects the access window, supported controls and toolkit preferences. Use Display scaling to enlarge the whole screen.

Press **Super + Alt + I** and **1** for Connections. Tab through controls to reach tray apps. The menu contents depend on the app.

### Finding things

| Action | Mouse | Keyboard |
| --- | --- | --- |
| Search apps | Apps on the dock or the Drift mark | Super + Space |
| Open controls | Network status or quick controls | Super + A |
| Read notifications or silence popups | Bell | Super + N |
| Switch workspaces | Home, Studio or Focus | Super + 1, 2 or 3 |
| Overview | Overview on dock | Super + Tab |
| Files, browser, terminal | Files, Firefox or Terminal | Super + E, B or Enter |
| Capture the screen | Screenshot in Settings | Print Screen |
| Hide or restore the desktop calendar | Click the clock | |
| Maximize or close a window | | Super + F or Super + W |
| Lock in Graphical login | Padlock in Settings | Super + L |
| Log out | Sign-out icon in Settings | Super + Shift + E |
| Shut down or restart | Power on the dock, then confirm | |

If you log out of Safe start, choose **1** in the console menu to reopen Drift. In Graphical login, logging out returns to the sign-in screen.

The Super key usually has the Windows logo. Click the Wi-Fi card for networks. Use its switch to turn the radio on or off. The Bluetooth card opens pairing controls when an adapter is present. Hardware that is missing should not appear connected. On a machine with no adjustable backlight, use the display's controls. Safe start has no password, so lock is unavailable there by design.

### Everyday controls

- Open **Settings** on the dock or press **Super + Alt + I**. Use 1 to 9 to change sections. **Super + A** opens the small quick panel. Wi-Fi, Bluetooth, brightness, microphone and battery need real hardware. NetworkManager, Blueman and the mixer handle detailed device dialogs.
- On **Displays**, choose a scale, then confirm within 15 seconds. The old scale returns automatically if you do nothing. The arrangement controls require more than one output. Safe start exposes one software screen. Use native graphics for multiple displays.
- On **Appearance**, choose Wallpaper, Tide, Iris or Rose. Press **Super + Shift + D** to change light and dark modes. Save and reopen FeatherPad for page colors. Open Foot terminals follow the mode automatically. Press Alt + Home in Firefox to open Drift Home after first-run setup. Search for Live guide in Apps for offline help. Use **Super + Shift + Space** to switch among US English, UK English, German and Indian layouts.
- In **Power**, select one of the profiles the machine offers. Save work and shut down before moving the laptop. Ordinary live modes keep sleep off to protect the USB-backed system. For sleep testing only, choose **RAM login + sleep** on a machine with at least 6 GiB. It copies the system to memory and asks for a temporary password as above. Sleep still requires support from your hardware. All modes keep hibernation off. Keep your USB connected until power-off.
- **Super + Print Screen** saves a screenshot. **Super + Shift + R** starts or stops recording. The REC indicator also stops it. Copy the silent video from Videos before shutdown. Recording stops around 10 minutes, 256 MiB or low space, whichever comes first.
- In Apps, open **Screen sharing check**. Use **Start local call**, allow Firefox, then choose a surface and click **Share**. Close private windows first. Check that the receiving preview updates, then press **Stop**. This test connects two local browser peers. There is no remote participant.
- **Super + V** opens opt-in clipboard history. It keeps up to 20 recent short text items in the live session. Apps may omit the sensitive flag. Leave it off for private text. Turning history off clears the list. The current system clipboard is separate. In Graphical login, locking stops history and local recording.

### Apps and files

**Super + Alt + I**, then **9**, opens Default apps. Pick a compatible program for a file type. The choice lasts for the current live user session. Find the printable Drift shortcuts in Documents. In Files, right-click a folder to open Foot there.

Use Files for folders, FeatherPad for text, Ristretto for photos, Evince for PDFs, File Roller for archives and mpv for media. LibreOffice opens documents, sheets and slides. The first run can show a welcome dialog. Software needs a connection for its catalog. Save documents to another drive before leaving the session.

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

### Drift Dock

Press **Super + D** or right-click an icon. Search by app name, choose a matching entry, then press **+ Pin**. Drag rows or select one and choose Earlier or Later. Remove deletes the pin only. Clear empties the list. Use Hidden for an empty dock. Reset and Apply restore the default order, size and visibility.

Choose Bottom, Top, Left or Right, then Start, Center or End. The bar moves to the opposite edge with a top dock. Auto-hide leaves a narrow handle at the screen edge. Move the pointer there to open it. Scroll to reach extra pins. Super + Space opens the launcher even with both panels hidden. Use Studio for glass, colors and panel presets. Close one editor before using the other. Save changes using Apply. A live USB forgets these choices on shutdown.

The Balanced layout uses an icon dock. Right-click an icon to change labels or pins. Click a recognized running app to focus it. Shift-click to request a new window. Click the panel clock to toggle the calendar. Escape closes it. Keep the live USB connected until shutdown.

## Desktop changes in 0.15

- **Launcher** — Super + Space opens the app library. Ctrl + Tab cycles categories. Type words in any order to search across all apps. Press Enter to open the selected result or Escape to dismiss.
- **Dock** — A longer mark indicates the focused window. Click again to cycle through matching windows. Middle-click or Shift-click requests another instance where the app supports it. Right-click opens the dock editor. Running apps with recognized IDs can appear temporarily without being pinned.
- **Files** — Use the back and forward arrows for history, Ctrl + L for a path and Ctrl + F for a folder filter. Click Name, Size or Modified to change the sort order. Right-click an item for actions or blank space to create a file or folder. Transfers still refuse to overwrite existing items.
- **Settings** — Use Ctrl + F to find a section by topic, such as battery or font. The active appearance, accent and readability switches reflect the saved theme. Device and session tools still open in the shell.

Live USB changes are temporary. Keep the drive connected and copy any work you want to keep to separate storage.

## North Point in 0.16

The desktop opens without an onboarding window. Press **Super + P** to launch Studio. North Point is the new default. Glacier, Afterglow and your own images remain available in the wallpaper step. The accent follows the wallpaper when **Wallpaper** is selected.

Click the clock to view a month above open applications. Use the arrow keys to change months and Escape to close. If the clock calendar is disabled in Studio, enable it under Panels & time. Drift app windows have a close button in the toolbar. Closing a busy terminal can prompt for confirmation.

## North Point controls

- Super + A opens Quick settings. Tab moves through controls. Use Left and Right on a volume or brightness slider for five-point steps when the device supports it.
- Super + N opens Notifications. Press Ctrl + D in either main panel to toggle Do not disturb. Ordinary messages stay in history, urgent messages can still interrupt, and transient messages are never saved. Ctrl + Delete clears the inbox. Escape closes a panel.
- For protected live use choose Graphical login, set a temporary password twice and sign in as drift. Super + L locks that session. Type the password and press Enter to return. Safe start deliberately skips the password and lock.
