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
    signal context(real px, real py)
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.RightButton
        onClicked: mouse => sky.context(mouse.x, mouse.y)
    }
    Image {
        anchors.fill: parent
        source: Tint.layout.uri || "file:///usr/share/myos-drift/north-point.png"
        // Decode at output scale instead of keeping a full 4K image on a small display.
        sourceSize: Qt.size(Math.ceil(sky.width * Screen.devicePixelRatio),
                            Math.ceil(sky.height * Screen.devicePixelRatio))
        asynchronous: true
        fillMode: Image.PreserveAspectCrop
        cache: false
        onStatusChanged: if (status === Image.Error) console.warn("Drift wallpaper unavailable")
    }
    Rectangle { anchors.fill:parent; color:Tint.shade }
}
