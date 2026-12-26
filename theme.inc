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
python "$source_dir/north-point.py" locked-day.svg | rsvg-convert >usr/share/myos-drift/locked-day.png

docs=usr/share/doc/myos-drift
for f in start.html guide.html guide.js main.js drift.css; do
    install -Dm644 "$source_dir/$f" "$docs/$f"
done
install -Dm644 "$source_dir/shell/drift.svg" "$docs/drift.svg"
# Keep local resources in the same file origin for Firefox and Electron.
cp usr/share/sddm/themes/myos-drift/wall.jpg "$docs/wall.jpg"
mkdir -p usr/lib/firefox/distribution
cat >usr/lib/firefox/distribution/policies.json <<'END'
{"policies":{"Homepage":{"URL":"file:///usr/share/doc/myos-drift/start.html","Locked":false,"StartPage":"homepage"}}}
END
sed -i 's@^Exec=.*@Exec=/usr/bin/electron44 /usr/share/doc/myos-drift/main.js@' usr/share/applications/myos-live-guide.desktop

# Recheck the document colors when opening after a change of mode.
cat >usr/bin/drift-editor <<'END'
#!/usr/bin/bash
drift-theme editor || true
exec /usr/bin/featherpad "$@"
END
chmod 755 usr/bin/drift-editor
