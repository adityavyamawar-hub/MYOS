chmod 755 usr/lib/myos-drift/{request-logout,session}
install -Dm755 "$source_dir/drift-studio" usr/bin/drift-studio
rsvg-convert "$source_dir/cove.svg" -o usr/share/myos-drift/cove.png
rsvg-convert "$source_dir/shore.svg" -o usr/share/myos-drift/shore.png
python "$source_dir/north-point.py" | rsvg-convert -o usr/share/myos-drift/north-point.png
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
ConditionPathExists=%h/.config/drift/show-setup
[Service]
ExecStart=/usr/bin/drift-studio --first
EOF
ln -s ../drift-studio.service etc/systemd/user/niri.service.wants/drift-studio.service
install -Dm755 "$source_dir/drift-snapshot" usr/bin/drift-snapshot
for f in policy service window;do
    install -Dm644 "$source_dir/installer/$f.py" "usr/lib/myos-drift/installer/$f.py"
done
install -Dm644 "$source_dir/installer/drift-setup.service" etc/systemd/system/drift-setup.service
ln -s ../drift-setup.service etc/systemd/system/multi-user.target.wants/drift-setup.service
install -Dm755 "$source_dir/vm-install" usr/lib/myos-drift/vm-install
sed -i '/^ConditionKernelCommandLine=!myos.login/a ConditionKernelCommandLine=!myos.install=1' etc/systemd/system/getty@tty1.service.d/90-myos-live.conf
cat >etc/systemd/system/drift-install.service <<'EOF'
[Unit]
Description=Recover a Drift virtual machine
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

# Cage hosts a second compositor in software mode. Give only its outer
# pointer a transparent one-pixel Xcursor. Niri explicitly uses Adwaita.
python - <<'PY'
from pathlib import Path
import struct
folder = Path("usr/share/myos-drift/seat/default/cursors")
folder.mkdir(parents=True, exist_ok=True)
image = 0xfffd0002
cursor = (struct.pack("<4sIII", b"Xcur", 16, 0x10000, 1)
          + struct.pack("<III", image, 24, 28)
          + struct.pack("<9I", 36, image, 24, 1, 1, 1, 0, 0, 50)
          + bytes(4))
for name in ("left_ptr", "default", "arrow", "top_left_arrow"):
    (folder / name).write_bytes(cursor)
PY
