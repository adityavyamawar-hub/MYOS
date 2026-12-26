import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: sky
    anchors { left: true; right: true; top: true; bottom: true }
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "myos-drift-wallpaper"
    exclusionMode: ExclusionMode.Ignore
    color: "#101d29"
    mask: Region {}
    Image {
        anchors.fill: parent
        source: Tint.layout.uri || "file:///usr/share/sddm/themes/myos-drift/wall.jpg"
        asynchronous: true
        fillMode: Image.PreserveAspectCrop
        cache: false
        onStatusChanged: if (status === Image.Error) console.warn("Drift wallpaper unavailable")
    }
    Rectangle { anchors.fill:parent; color:Tint.shade }
}
