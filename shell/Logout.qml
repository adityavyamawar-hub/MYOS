import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: prompt
    visible: false
    color: "#7304121c"
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "myos-drift-logout"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    onVisibleChanged: if (visible) card.forceActiveFocus()
    function confirm() {
        if (!visible) return
        visible = false
        // Use a separate unit so shutting down the shell does not interrupt logout.
        Quickshell.execDetached(["systemd-run","--user","--collect","--unit=myos-drift-signout",
            "/opt/drift/shell/finish-logout", Quickshell.env("NIRI_SOCKET")])
    }
    MouseArea { anchors.fill: parent; onClicked: prompt.visible = false }
    Rectangle {
        id: card
        anchors.centerIn: parent
        width: Math.min(444,parent.width-30); height: 220
        color: "#f31a2d39"; border.color: "#72819aa7"; radius: 26
        focus: true
        Keys.onEscapePressed: prompt.visible = false
        Keys.onReturnPressed: event => { if (!event.isAutoRepeat) prompt.confirm() }
        Keys.onEnterPressed: event => { if (!event.isAutoRepeat) prompt.confirm() }
        MouseArea { anchors.fill: parent }
        Image { x: 26; y: 24; source: "drift.svg"; width: 27; height: 27 }
        Text { x: 28; y: 61; text: "Log out of Drift?"; font.pixelSize: 25; font.weight: Font.DemiBold; color: "#fbf6ef" }
        Text { x: 28; y: 102; text: "Save your work first. Open apps will close."; font.pixelSize: 15; color: "#cbd8e2" }
        Row {
            x: 26; y: 150; spacing: 12
            Repeater {
                model: ["Cancel   ·   Esc", "Log out   ·   Enter"]
                delegate: Rectangle {
                    required property string modelData
                    required property int index
                    width: (card.width-64)/2; height: 44; radius: 15
                    color: index ? "#f3d480" : hover.containsMouse ? "#38ffffff" : "#19ffffff"
                    Text { anchors.centerIn: parent; text: parent.modelData; color: parent.index ? "#262116" : "#e6f0f6"; font.pixelSize: 15; font.weight: Font.DemiBold }
                    MouseArea {
                        id: hover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: { if (parent.index) prompt.confirm(); else prompt.visible = false }
                    }
                }
            }
        }
    }
}
