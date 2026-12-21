# Use GTK for app settings and files. Require an explicit choice for every cast.
cat >etc/xdg/xdg-desktop-portal/niri-portals.conf <<'END'
[preferred]
default=gtk;
org.freedesktop.impl.portal.FileChooser=gtk;
org.freedesktop.impl.portal.Settings=gtk;
org.freedesktop.impl.portal.Screenshot=wlr;
org.freedesktop.impl.portal.ScreenCast=wlr;
END
install -Dm755 "$source_dir/choose-share" usr/lib/myos-drift/choose-share
mkdir -p etc/xdg/xdg-desktop-portal-wlr
cat >etc/xdg/xdg-desktop-portal-wlr/config <<'END'
[screencast]
max_fps=30
chooser_type=dmenu
chooser_cmd=/usr/lib/myos-drift/choose-share
END
for name in drift-control drift-capture; do
    install -Dm755 "$source_dir/$name" "usr/bin/$name"
done
cat >etc/systemd/user/drift-record.service <<'END'
[Unit]
Description=Drift screen recording
Requisite=niri.service
After=niri.service
PartOf=graphical-session.target niri.service
[Service]
Type=exec
ExecStart=/usr/bin/drift-capture
ExecStartPost=-/opt/drift/qs/bin/qs -p /opt/drift/shell ipc call drift recordingChanged true
ExecStopPost=-/opt/drift/qs/bin/qs -p /opt/drift/shell ipc call drift recordingChanged false
KillMode=mixed
TimeoutStopSec=14
END
cat >etc/systemd/user/drift-clips.service <<'END'
[Unit]
Description=Drift temporary text history
Requisite=niri.service
After=niri.service
PartOf=graphical-session.target niri.service
[Service]
Type=exec
ExecStartPre=/usr/bin/drift-control enable
ExecStart=/usr/bin/wl-paste --no-newline --type text --watch /usr/bin/drift-control clip-in
ExecStopPost=/usr/bin/drift-control clean
UMask=0077
END
cat >etc/systemd/user/drift-revert.timer <<'END'
[Unit]
Description=Undo an unconfirmed display change
PartOf=niri.service
[Timer]
OnActiveSec=15s
AccuracySec=300ms
RemainAfterElapse=no
END
cat >etc/systemd/user/drift-revert.service <<'END'
[Unit]
Description=Restore the previous display layout
PartOf=niri.service
[Service]
Type=oneshot
ExecStart=/usr/bin/drift-control revert
END
for panel in capture clipboard defaults; do
    if [[ $panel == capture ]]; then title="Screen Capture"; icon=camera-video
    elif [[ $panel == defaults ]]; then title="Default apps"; icon=applications-other
    else title=Clipboard; icon=edit-paste; fi
    cat >usr/share/applications/drift-$panel.desktop <<END
[Desktop Entry]
Name=$title
Type=Application
Icon=$icon
Exec=/opt/drift/qs/bin/quickshell -p /opt/drift/shell ipc call drift preferences $panel
Categories=Utility;
END
done
install -Dm755 "$source_dir/drift-verify" usr/bin/drift-verify
install -Dm644 "$source_dir/call-check.html" usr/share/doc/myos-drift/call-check.html

for tool in portal recorder; do
    install -Dm755 "$source_dir/compat/drift-$tool" "usr/lib/myos-drift/drift-$tool"
    install -Dm644 "$source_dir/compat/$tool-LICENSE" "usr/share/licenses/myos-drift/$tool-LICENSE"
done
mkdir -p etc/systemd/user/xdg-desktop-portal-wlr.service.d
cat >etc/systemd/user/xdg-desktop-portal-wlr.service.d/90-drift.conf <<'END'
[Unit]
Wants=pipewire.service
After=pipewire.service
[Service]
ExecStart=
ExecStart=/usr/lib/myos-drift/drift-portal
END
cat >usr/share/applications/drift-call.desktop <<'END'
[Desktop Entry]
Name=Screen sharing check
Type=Application
Icon=firefox
Exec=firefox file:///usr/share/doc/myos-drift/call-check.html
Categories=Utility;
END

# The live system reads its root filesystem from removable storage.
# A USB reset during suspend can invalidate the backing device.
mkdir -p etc/systemd/sleep.conf.d
cat >etc/systemd/sleep.conf.d/90-drift-live.conf <<'END'
[Sleep]
AllowSuspend=no
AllowHibernation=no
AllowSuspendThenHibernate=no
AllowHybridSleep=no
END

for helper in ram-sleep legacy; do
    install -Dm755 "$source_dir/$helper" "usr/lib/myos-drift/$helper"
done
cat >etc/systemd/system/drift-ram-sleep.service <<'END'
[Unit]
Description=Check whether the live root is entirely in RAM
ConditionKernelCommandLine=myos.ram=1
After=local-fs.target
Before=systemd-logind.service
DefaultDependencies=no
Conflicts=shutdown.target
Before=shutdown.target
[Service]
Type=oneshot
ExecStart=/usr/lib/myos-drift/ram-sleep
RemainAfterExit=yes
END
ln -s ../drift-ram-sleep.service etc/systemd/system/multi-user.target.wants/

# swaylock -f returns only after the compositor confirms the lock.
cat >etc/systemd/user/drift-screen-lock.service <<'END'
[Unit]
Description=Drift protected screen
ConditionKernelCommandLine=myos.login=1
PartOf=niri.service graphical-session.target
After=niri.service
[Service]
Type=forking
ExecStart=/usr/bin/drift-lock --session
TimeoutStartSec=10
END
