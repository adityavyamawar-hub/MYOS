chmod 755 usr/lib/myos-drift/{request-logout,session}
install -Dm755 "$source_dir/drift-studio" usr/bin/drift-studio
rsvg-convert "$source_dir/shore.svg" -o usr/share/myos-drift/shore.png
cat >usr/share/applications/drift-studio.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Drift Studio
Exec=drift-studio
Icon=preferences-desktop-theme
Categories=Settings;
EOF
cat >etc/systemd/user/drift-studio.service <<'EOF'
[Unit]
Description=Welcome to Drift
After=niri.service myos-drift-shell.service
PartOf=niri.service graphical-session.target
ConditionPathExists=!%h/.config/drift/ready
[Service]
ExecStart=/usr/bin/drift-studio --first
EOF
ln -s ../drift-studio.service etc/systemd/user/niri.service.wants/drift-studio.service
install -Dm755 "$source_dir/vm-install" usr/lib/myos-drift/vm-install
sed -i '/^ConditionKernelCommandLine=!myos.login/a ConditionKernelCommandLine=!myos.install=1' etc/systemd/system/getty@tty1.service.d/90-myos-live.conf
cat >etc/systemd/system/drift-install.service <<'EOF'
[Unit]
Description=Install Drift to an empty VirtualBox disk
ConditionKernelCommandLine=myos.install=1
After=systemd-user-sessions.service
[Service]
Type=oneshot
StandardInput=tty-force
StandardOutput=tty
StandardError=tty
TTYPath=/dev/tty1
TimeoutStartSec=infinity
ExecStart=/usr/lib/myos-drift/vm-install
EOF
ln -s ../drift-install.service etc/systemd/system/multi-user.target.wants/drift-install.service
install -Dm755 "$source_dir/drift-dock" usr/bin/drift-dock
cat >usr/share/applications/drift-dock.desktop <<'EOF'
[Desktop Entry]
Type=Application
Name=Drift Dock
Exec=drift-dock
Icon=preferences-desktop
Categories=Settings;
EOF
install -Dm755 "$source_dir/drift-display-check" usr/bin/drift-display-check
source "$source_dir/apps12.inc"
