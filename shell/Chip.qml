import QtQuick
Rectangle {
    id: chip
    property string label
    property string icon
    property bool filled: false
    property color ink: filled ? Tint.contrast : Tint.text
    property color tone: Tint.accent
    property int size: Tint.large ? 17 : 14
    signal hit()
    implicitWidth: Math.max(34, content.width + (label ? 24: 12))
    implicitHeight: 36
    radius: Math.min(Tint.buttonRadius,height/2)
    color: filled ? (mouse.containsMouse ? Qt.lighter(tone,1.08) : tone) : mouse.containsMouse || activeFocus ? Tint.hover : Tint.chip
    border.width: activeFocus ? 3 : 1
    border.color: activeFocus ? (filled ? Tint.contrast : tone) : filled ? "transparent" : Tint.line
    Behavior on color { ColorAnimation { duration: Tint.motion } }
    opacity: enabled ? 1 : 0.52
    activeFocusOnTab: true
    Accessible.role: Accessible.Button
    Accessible.name: label || icon
    Accessible.onPressAction: hit()
    Keys.onReturnPressed: hit()
    Keys.onEnterPressed: hit()
    Keys.onSpacePressed: hit()
    Row {
        id: content
        anchors.centerIn: parent; spacing: 9
        Glyph { visible: !!chip.icon; text: chip.icon; color: chip.ink; font.pixelSize: 18; anchors.verticalCenter: parent.verticalCenter }
        Text { font.family:Tint.face; visible: !!chip.label; text: chip.label; textFormat: Text.PlainText; font.pixelSize: chip.size; font.weight: Font.DemiBold; color: chip.ink; anchors.verticalCenter: parent.verticalCenter }
    }
    MouseArea { id: mouse; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; hoverEnabled: true; onClicked: chip.hit() }
}
