rsvg-convert "$source_dir/locked.svg" > usr/share/myos-drift/locked.png
mkdir -p usr/share/glib-2.0/schemas
cat >usr/share/glib-2.0/schemas/90_drift.gschema.override <<'END'
[org.gnome.desktop.interface]
color-scheme='prefer-dark'
toolkit-accessibility=true
icon-theme='Adwaita'
END
install -Dm644 "$source_dir/base.kdl" usr/share/myos-drift/base.kdl
for file in "$source_dir"/shell/*.{qml,svg}; do
    install -Dm644 "$file" "opt/drift/shell/${file##*/}"
done
for name in ask-logout finish-logout; do
    install -Dm755 "$source_dir/shell/$name" "opt/drift/shell/$name"
done
mkdir -p etc/skel/.config/{autostart,gtk-3.0,gtk-4.0} etc/skel/{Downloads,Documents,Pictures,Music,Videos} etc/xdg/xdg-desktop-portal
ln -s /usr/lib/systemd/system/bluetooth.service etc/systemd/system/multi-user.target.wants/
ln -s /usr/lib/systemd/system/bluetooth.service etc/systemd/system/dbus-org.bluez.service
cat >etc/skel/.config/autostart/nm-applet.desktop <<'END'
[Desktop Entry]
Type=Application
Name=NetworkManager
Exec=nm-applet --indicator
Hidden=true
END
cat >etc/systemd/user/drift-network.service <<'END'
[Unit]
Description=NetworkManager tray and Wi-Fi prompts for Drift
After=niri.service
BindsTo=niri.service
PartOf=niri.service graphical-session.target
[Service]
ExecStart=/usr/bin/nm-applet --indicator
END
cat >etc/skel/.config/autostart/blueman.desktop <<'END'
[Desktop Entry]
Type=Application
Name=Bluetooth
Exec=blueman-applet
Hidden=true
END
cat >etc/systemd/user/drift-bluetooth.service <<'END'
[Unit]
Description=Bluetooth pairing for Drift
After=niri.service
BindsTo=niri.service
PartOf=niri.service graphical-session.target
ConditionPathIsDirectory=/sys/class/bluetooth
[Service]
ExecStart=/usr/bin/blueman-applet
END
cat >etc/systemd/user/drift-polkit.service <<'END'
[Unit]
Description=Authorization prompts for Drift
After=niri.service
BindsTo=niri.service
PartOf=niri.service graphical-session.target
[Service]
ExecStart=/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1
Restart=on-failure
RestartSec=5
END
for service in drift-polkit drift-bluetooth drift-network; do
    ln -s ../$service.service etc/systemd/user/niri.service.wants/
done
mkdir -p etc/systemd/user/sockets.target.wants etc/systemd/user/pipewire.service.wants
for name in pipewire pipewire-pulse; do
    ln -s /usr/lib/systemd/user/$name.socket etc/systemd/user/sockets.target.wants/
done
ln -s /usr/lib/systemd/user/wireplumber.service etc/systemd/user/pipewire.service.wants/
cat >etc/skel/.config/gtk-3.0/settings.ini <<'END'
[Settings]
gtk-icon-theme-name=Adwaita
gtk-font-name=Adwaita Sans 10
gtk-cursor-theme-name=Adwaita
END
cat >etc/skel/.config/gtk-4.0/settings.ini <<'END'
[Settings]
gtk-icon-theme-name=Adwaita
gtk-font-name=Adwaita Sans 10
END
# A system fallback for new users and a per-account copy for XDG clients.
install -Dm644 "$source_dir/mimeapps.list" etc/xdg/mimeapps.list
install -Dm644 "$source_dir/mimeapps.list" etc/skel/.config/mimeapps.list
install -Dm755 "$source_dir/drift-defaults" usr/bin/drift-defaults
mkdir -p etc/skel/.config/Thunar
cat >etc/skel/.config/Thunar/uca.xml <<'END'
<?xml version="1.0" encoding="UTF-8"?>
<actions><action>
  <icon>utilities-terminal</icon>
  <name>Open Terminal Here</name>
  <unique-id>drift-terminal</unique-id>
  <description>Start Foot in this folder</description>
  <command>foot --working-directory %f</command>
  <patterns>*</patterns>
  <directories/>
</action></actions>
END
cat >usr/share/applications/drift-settings.desktop <<'END'
[Desktop Entry]
Name=Drift Settings
Comment=Displays, keyboard, sound, appearance, Wi-Fi, Bluetooth, privacy and power
Icon=preferences-system
Exec=/opt/drift/qs/bin/quickshell -p /opt/drift/shell ipc call drift preferences devices
Type=Application
Categories=Settings;
END
cat >usr/share/applications/drift-history.desktop <<'END'
[Desktop Entry]
Name=Notifications
Comment=History and do not disturb
Icon=preferences-system-notifications
Exec=/opt/drift/qs/bin/quickshell -p /opt/drift/shell ipc call drift history
Type=Application
Categories=Utility;
END
cat >usr/share/applications/drift-wifi.desktop <<'END'
[Desktop Entry]
Name=Wi-Fi and network
Comment=See nearby networks and edit connections
Icon=network-wireless
Exec=/opt/drift/qs/bin/quickshell -p /opt/drift/shell ipc call drift network
Type=Application
Categories=Settings;
END
cat >usr/share/doc/myos-drift/live-guide <<'END'
#!/usr/bin/bash
printf '\n  MYOS   /   DRIFT     ·     LIVE 0.8\n\n'
printf '  Super + Space   Search apps       Super + N      Notifications\n'
printf '  Super + A       Controls          Super + Enter  Terminal\n'
printf '  Super + E       Files             Super + B      Firefox\n'
printf '  Super + W       Close window      Super + F      Maximize\n'
printf '  Super + 1/2/3   Workspaces        Super + Tab    Overview\n'
printf '  Super + L       Lock (Graphical login only)      Print    Screenshot\n\n'
printf '  Super + I       Settings          Super + V      Clipboard history\n'
printf '  Super + Shift + R   Record or stop recording     Super + Shift + Space   Layout\n\n'
printf '  Super + Shift + D   Switch the desktop between light and dark\n'
printf '  For suspend, choose RAM login on a system with at least 6 GiB.\n'
printf '  Open Settings to join Wi-Fi or change sound and brightness.\n'
printf '  Choose Graphical login at boot for password protection.\n'
printf '  Files, passwords and software in this live session are temporary.\n'
printf '  Save work on another drive before using the power menu.\n\n'
read -r -p '  Press Enter to close '
END

# X11 shaped resizes leave stale pixels around XEyes under Xwayland.
printf '%s\n' 'XEyes*shapeWindow: false' >etc/skel/.Xdefaults

# A real first document for the viewer, also available without networking.
rsvg-convert --format pdf -o "etc/skel/Documents/Drift shortcuts.pdf" "$source_dir/shortcuts.svg"

install -Dm755 "$source_dir/drift-access" usr/bin/drift-access
cat >usr/share/applications/drift-access.desktop <<'END'
[Desktop Entry]
Type=Application
Name=Access & Languages
Comment=Screen reader, text size, contrast, motion and typing
Keywords=Orca;Accessibility;Fcitx;Arabic;Hindi;Chinese;Keyboard;RTL;
Exec=/usr/bin/drift-access
Icon=preferences-desktop-accessibility
Categories=Settings;Accessibility;
END
mkdir -p etc/skel/.config/fcitx5
cat >etc/skel/.config/fcitx5/profile <<'END'
[Groups/0]
Name=Drift
Default Layout=us
DefaultIM=pinyin

[Groups/0/Items/0]
Name=keyboard-us
Layout=

[Groups/0/Items/1]
Name=pinyin
Layout=

[GroupOrder]
0=Drift
END
cat >etc/systemd/user/drift-input.service <<'END'
[Unit]
Description=Drift multilingual input
After=niri.service
PartOf=niri.service graphical-session.target
ConditionEnvironment=WAYLAND_DISPLAY
[Service]
ExecStart=/usr/bin/fcitx5 -D
Restart=on-failure
RestartSec=5
END
ln -s ../drift-input.service etc/systemd/user/niri.service.wants/
