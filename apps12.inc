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
for file in drift_tools.py tools_main.py files.py desktop.py settings.py store.py test-tools.py terminal.py;do
    install -Dm644 "$source_dir/$file" "usr/lib/myos-drift/apps/$file"
done
for tool in files terminal settings store;do
    printf '#!/bin/sh\nexec /usr/bin/python -B /usr/lib/myos-drift/apps/tools_main.py %s "$@"\n' "$tool" >usr/bin/drift-$tool
    chmod 755 usr/bin/drift-$tool
done
for tool in files terminal;do
    icon=folder
    if [[ $tool == terminal ]];then icon=utilities-terminal;fi
    cat >usr/share/applications/drift-$tool.desktop <<EOF
[Desktop Entry]
Type=Application
Name=Drift ${tool^}
Exec=drift-$tool
Icon=$icon
Categories=System;
StartupNotify=true
EOF
done
cat >usr/share/applications/drift-store.desktop <<EOF
[Desktop Entry]
Type=Application
Name=Drift App Store
Exec=drift-store
Icon=system-software-install
Categories=System;PackageManager;
Keywords=Software;Apps;Updates;
StartupNotify=true
EOF
