install -Dm755 "$source_dir/set-live-password" usr/lib/myos-drift/set-live-password
install -Dm755 "$source_dir/drift-lock" usr/bin/drift-lock
install -Dm644 "$source_dir/Greeter.qml" usr/share/sddm/themes/myos-drift/Main.qml
install -Dm644 usr/share/wayland-sessions/myos-drift.desktop usr/share/myos-drift/wayland-sessions/myos-drift.desktop
cat >etc/sddm.conf.d/95-drift.conf <<'END'
[Wayland]
SessionDir=/usr/share/myos-drift/wayland-sessions
END
ln -s /usr/lib/systemd/system/sddm.service etc/systemd/system/display-manager.service
mkdir -p etc/systemd/system/sddm.service.d
cat >etc/systemd/system/sddm.service.d/90-live.conf <<'END'
[Unit]
ConditionKernelCommandLine=myos.login=1
Requires=drift-password.service
After=drift-password.service
[Service]
Environment=QT_QUICK_BACKEND=software
END
cat >etc/systemd/system/drift-password.service <<'END'
[Unit]
Description=Choose a temporary MyOS live password
ConditionKernelCommandLine=myos.login=1
After=systemd-user-sessions.service getty@tty1.service
Conflicts=getty@tty1.service
Before=sddm.service
[Service]
Type=oneshot
RemainAfterExit=yes
StandardInput=tty-force
StandardOutput=tty
StandardError=tty
TTYPath=/dev/tty1
TTYReset=yes
TimeoutStartSec=infinity
ExecStart=/usr/lib/myos-drift/set-live-password
END
cat >etc/systemd/user/drift-idle.service <<'END'
[Unit]
Description=Drift session lock and idle handling
PartOf=niri.service graphical-session.target
After=niri.service
ConditionKernelCommandLine=myos.login=1
[Service]
ExecStart=/usr/bin/swayidle -w timeout 300 /usr/bin/drift-lock timeout 600 "niri msg action power-off-monitors" resume "niri msg action power-on-monitors" before-sleep /usr/bin/drift-lock lock /usr/bin/drift-lock
Restart=on-failure
RestartSec=5
END
ln -s ../drift-idle.service etc/systemd/user/niri.service.wants/drift-idle.service
