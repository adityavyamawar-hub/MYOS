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
