# Everyday tools in Drift 0.13

Press the Windows key (Super) with **E**, **Enter** or **I**. The three main dock shortcuts and app search also open the new windows. The original tools remain available by adding **Alt** to each shortcut.

## Files • Super + E

Browse local folders using Places, the address field, Back and Up. Ctrl + L focuses the address, Ctrl + F filters the list, Ctrl + H toggles hidden items and F5 refreshes. Enter opens an item. Start a terminal here with the Terminal button.

Use Ctrl + N for a new folder and F2 to rename a selected item. With the file list focused, use Ctrl + C or Ctrl + X, open the destination folder and press Ctrl + V. This clipboard is private to the current Files window. Existing names are protected. Delete asks before sending an item to Trash. If the volume has no Trash the operation may fail. There is no permanent-delete fallback.

For multi-selection, folder copies, cross-filesystem moves, remote locations or Trash recovery, choose Thunar. Files currently uses a single selection and reads folder listings synchronously. Very large or slow folders may take time. Existing folder associations still use Thunar.

## Terminal • Super + Enter

A VTE terminal runs your local account shell. Ctrl + Shift + T opens a tab. Ctrl + Shift + C and V copy and paste. Use the minus and plus buttons for zoom. Exit the shell with `exit` or Ctrl + D. Ctrl + Shift + W asks before closing a running tab. The close-window action asks before ending active shells. Save work before signing out. New tabs start in the initial launch directory. Super + Alt + Enter opens Foot.

## Settings • Super + I

Choose Appearance for light or dark mode, wallpaper-based or preset accents, readability and motion. Studio and Dock open the layout tools. Apps changes the hidden-file default for new Files windows and the terminal font size. Devices and Session open the existing Drift controls for networking, audio, displays, keyboard, clipboard, capture, power and default apps. The Session page also checks the active display and required panels. Super + Alt + I opens the original settings panel directly.

Preferences are local. In a live session, changes expire on shutdown. Install only in the documented disposable VirtualBox configuration to test persistence.

## Implementation and testing

The three applications use Glass on GTK 3. The terminal uses Arch's VTE 2.91 GTK 3 library for terminal emulation. Neither a new compositor nor a replacement low-level toolkit is included. `test-tools.py` requires the app dependencies, a graphical session and a disposable test user. It checks new file and folder operations, overwrite refusal, preferences, tabs and real shell output in a temporary directory.

## Drift 0.18

- Files shows free space on the current filesystem and clickable parent folders. On a live USB the writable overlay may be smaller than the physical drive. Ctrl+L edits the full path and Ctrl+F filters the current directory.
- Terminal searches the current tab with Ctrl+Shift+F. Enter moves forward, Previous moves back and Escape returns to the shell. Queries are literal and case insensitive.
- Settings shows North Point artwork, active color choices and the selected section. Use Ctrl+F to find an option or go to Apps for font size, hidden files and the store.
- The dock shopping bag opens Drift App Store. Browse installed launchers by category, type to filter and press Enter to open the selected result. Refresh reloads the library. Online search, downloads and update management open GNOME Software and depend on configured sources. Live changes are temporary.

In a disposable graphical live session run `python -B /usr/lib/myos-drift/apps/test-tools.py` as the live user to exercise the apps. It uses a temporary folder and opens test shell tabs.
