import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: prompt
    property string mode: "logout"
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
        if (mode!=="logout") { Quickshell.execDetached(["systemctl",mode==="restart"?"reboot":"poweroff"]); return }
        // Use a separate unit so shutting down the shell does not interrupt logout.
        Quickshell.execDetached(["systemd-run","--user","--collect","--unit=myos-drift-signout",
            "/opt/drift/shell/finish-logout", Quickshell.env("NIRI_SOCKET")])
    }
    MouseArea { anchors.fill: parent; onClicked: prompt.visible = false }
    Rectangle {
        id: card
        anchors.centerIn: parent
        width: Math.min(444,parent.width-30); height: prompt.mode==='logout'?220:246
        color: Tint.top; border.color: Tint.rim; radius:Tint.panelRadius
        focus: true
        Keys.onEscapePressed: prompt.visible = false
        Keys.onReturnPressed: event => { if (!event.isAutoRepeat) prompt.confirm() }
        Keys.onEnterPressed: event => { if (!event.isAutoRepeat) prompt.confirm() }
        MouseArea { anchors.fill: parent }
        Image { x: 26; y: 24; source: "drift.svg"; width: 27; height: 27 }
        Text { font.family:Tint.face; x: 28; y: 61; text: prompt.mode==="logout"?"Log out of Drift?":prompt.mode==="restart"?"Restart MyOS?":"Shut down MyOS?"; font.pixelSize: 25; font.weight: Font.DemiBold; color: Tint.text }
        Text { font.family:Tint.face; x: 28; y: 102; text: "Save your work first. Open apps will close."; font.pixelSize: 15; color: Tint.secondary }
        Chip { visible:prompt.mode!=="logout"; x:25; y:134; height:32; label:prompt.mode==="restart"?"Switch to shut down":"Switch to restart"; onHit:prompt.mode=prompt.mode==="restart"?"power":"restart" }
        Row {
            x: 26; y: card.height-70; spacing:Tint.gap
            Repeater {
                model: ["Cancel   ·   Esc", prompt.mode==="logout"?"Log out   ·   Enter":prompt.mode==="restart"?"Restart   ·   Enter":"Shut down   ·   Enter"]
                delegate: Rectangle {
                    required property string modelData
                    required property int index
                    width: (card.width-64)/2; height: 44; radius: 15
                    color: index ? Tint.accent : hover.containsMouse ? Tint.line : Tint.chip
                    Text { font.family:Tint.face; anchors.centerIn: parent; text: parent.modelData; color: parent.index ? Tint.contrast : Tint.text; font.pixelSize: 15; font.weight: Font.DemiBold }
                    MouseArea {
                        id: hover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: { if (parent.index) prompt.confirm(); else prompt.visible = false }
                    }
                }
            }
        }
    }
}
