for file in glass.py drift_data.py suite.py; do
    install -Dm644 "$source_dir/$file" "usr/lib/myos-drift/apps/$file"
done
for name in notes tasks pulse; do
    case "$name" in
        notes) icon=accessories-text-editor ;;
        tasks) icon=emblem-default ;;
        pulse) icon=utilities-system-monitor ;;
    esac
    printf '#!/bin/sh\nexec /usr/bin/python -B /usr/lib/myos-drift/apps/suite.py %s\n' "$name" >"usr/bin/drift-$name"
    chmod 755 "usr/bin/drift-$name"
    cat >"usr/share/applications/drift-$name.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Drift ${name^}
Exec=drift-$name
Icon=$icon
Categories=Utility;
StartupNotify=true
EOF
done
