install -Dm755 "$source_dir/drift-theme" usr/bin/drift-theme
cat >etc/systemd/user/drift-theme.service <<'END'
[Unit]
Description=Drift appearance and desktop portal listener
After=niri.service
PartOf=niri.service graphical-session.target
BindsTo=niri.service
[Service]
ExecStart=/usr/bin/drift-theme follow
Restart=on-failure
RestartSec=3
END
ln -s ../drift-theme.service etc/systemd/user/niri.service.wants/
rsvg-convert "$source_dir/locked-day.svg" >usr/share/myos-drift/locked-day.png
