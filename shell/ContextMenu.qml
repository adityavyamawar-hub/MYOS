import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: menu
    visible: false
    color: "transparent"
    anchors { left: true; right: true; top: true; bottom: true }
    WlrLayershell.namespace: "myos-drift-context"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    exclusionMode: ExclusionMode.Ignore
    property real atX: 0
    property real atY: 0
    property bool fromBar: false
    property int selected: 0
    readonly property var actions: [
        ["\uf1de", fromBar ? "Customize bar" : "Personalize desktop", "Super I", ["drift-settings", fromBar ? "--bar" : "--desktop"]],
        ["\uf2d0", "Window layout", "Super Shift I", ["drift-settings","--niri"]],
        ["\uf00a", "Desktop widgets", "", ["drift-settings","--widgets"]],
        ["\uf009", "Workspace map", "Super Alt O", ["/opt/drift/qs/bin/quickshell","-p","/opt/drift/shell","ipc","call","drift","board"]],
        ["\uf03e", "Wallpaper and style", "Super P", ["drift-studio"]],
        ["\uf03a", "Arrange dock", "Super D", ["drift-dock"]],
        ["\uf201", "Task Manager", "", ["xfce4-taskmanager"]],
        ["\uf07b", "Open Files", "Super E", ["drift-files"]],
        ["\uf120", "Open Terminal", "Super Enter", ["drift-terminal"]]
    ]
    function showAt(px, py, bar) {
        atX = px
        atY = py
        fromBar = bar
        selected = 0
        visible = true
        panel.forceActiveFocus()
    }
    function launch(index) {
        visible = false
        // Niri launches apps outside the shell service's control group.
        Quickshell.execDetached(["niri","msg","action","spawn","--"].concat(actions[index][3]))
    }
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onPressed: menu.visible = false
    }
    Glass {
        id: panel
        width: Math.min(320, parent.width - 16)
        height: Math.min(content.height + 22, parent.height - 16)
        x: Math.max(8,Math.min(menu.atX,parent.width-width-8))
        y: Math.max(8,Math.min(menu.atY,parent.height-height-8))
        focus: true
        Keys.onEscapePressed: menu.visible = false
        Keys.onDownPressed: menu.selected = (menu.selected + 1) % menu.actions.length
        Keys.onUpPressed: menu.selected = (menu.selected + menu.actions.length - 1) % menu.actions.length
        Keys.onReturnPressed: menu.launch(menu.selected)
        Keys.onEnterPressed: menu.launch(menu.selected)
        Column {
            id: content
            x: 10; y: 10; width: parent.width - 20
            spacing: 2
            Text {
                text: menu.fromBar ? "  BAR" : "  DESKTOP"
                font.family: Tint.face; font.weight: Font.Bold; font.pixelSize: 11
                font.letterSpacing: 1.6; color: Tint.secondary; height: 26
                verticalAlignment: Text.AlignVCenter
            }
            Repeater {
                model: menu.actions
                delegate: Rectangle {
                    id: choice
                    required property var modelData
                    required property int index
                    width: content.width; height: 39
                    radius: Tint.buttonRadius
                    color: menu.selected === index ? Tint.hover : "transparent"
                    Accessible.name: modelData[1]
                    Accessible.role: Accessible.MenuItem
                    Accessible.onPressAction: menu.launch(index)
                    Glyph { x: 10; anchors.verticalCenter: parent.verticalCenter; font.pixelSize:16; text: choice.modelData[0] }
                    Text {
                        x: 40; anchors.verticalCenter: parent.verticalCenter
                        text: choice.modelData[1]; color: Tint.text; font.family: Tint.face
                        font.pixelSize: Tint.large ? 16 : 14; font.weight: Font.Medium
                    }
                    Text {
                        anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter
                        visible: !Tint.large && choice.width > 275
                        text: choice.modelData[2]; color: Tint.secondary; font.family: Tint.face; font.pixelSize: 12
                    }
                    MouseArea {
                        anchors.fill: parent; hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onPositionChanged: menu.selected = choice.index
                        onClicked: menu.launch(choice.index)
                    }
                }
            }
        }
    }
}
