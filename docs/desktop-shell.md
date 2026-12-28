# Drift desktop interaction guide

## Find and switch

Press **Super + Space**. You can still browse the app grid. Start typing to
search installed applications, open windows, actions and workspaces together.
Use the up and down arrows and press Enter to select. Escape dismisses the
launcher. The two extra filters also have buttons beside the app categories.

| Search | What happens |
| --- | --- |
| `@` | Show open windows, labeled by workspace. |
| `@ studio` | Find windows on Studio or with Studio in the title. |
| `> niri` | Open the Niri layout settings. |
| `> quiet` | Toggle Do Not Disturb. Critical alerts still appear. |
| `> home` | Return to the Home workspace. |

## Clock dashboard

Click the clock or press **Super + H**. Switch workspaces, select a window,
browse the calendar, silence ordinary alerts or open quick settings. A dot
under an inactive workspace identifies an occupied workspace when the bar
is at the top. With the bar at the bottom, the dot sits above the name.
Use **Settings → Desktop → Clock and dashboard** to hide media controls
or disable the clock click. Super + H remains available.

Media buttons depend on what the player advertises over MPRIS. A player
can decline previous and next even when play and pause work. With no
reported player, the panel uses the space for windows instead.

## Implementation

Drift keeps one Quickshell session and uses its existing Niri event stream,
notification server, clock, network status and wallpaper palette. Search
runs locally. It writes no query history. Typed text never becomes a shell
command. App launch goes through DesktopEntries, window focus uses Niri
IDs, and action names map to a fixed list in shell/shell.qml.

The design takes inspiration from the [DankMaterialShell launcher](https://github.com/AvengeMedia/DankMaterialShell/tree/master/quickshell/Modals/DLauncherV2),
[iNiR workspace overview](https://github.com/snowarch/iNiR/blob/main/modules/shared/overview/Overview.qml)
and [Noctalia control center](https://docs.noctalia.dev/noctalia/v5.6.0/control-center/).
Drift implements the features locally. No other shell or background daemon
needs to be installed.

Run `node tests/test_finder.js` to check search behavior independently of
the graphical session. Use `node tests/test_customizer.js` to check that the
website and desktop ship the same Niri configuration.
