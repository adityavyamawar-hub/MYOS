import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: overlay
    visible: false
    anchors { left: true; right: true; top: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "myos-drift-launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    color: "#49040e17"
    readonly property int count: results.count
    readonly property var apps: DesktopEntries.applications.values.filter(app => !app.noDisplay)
        .sort((a,b) => a.name.localeCompare(b.name))
    function toggle() { visible = !visible }
    onVisibleChanged: {
        input.clear()
        results.currentIndex = 0
        if (visible) input.forceActiveFocus()
    }
    function open(app) {
        if (!app) return
        visible = false
        app.execute()
    }
    MouseArea { anchors.fill: parent; onClicked: overlay.visible = false }
    Rectangle {
        id: glass
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.max(12,(parent.height-height)*0.38)
        width: Math.min(534, parent.width-40)
        height: 153 + results.height
        radius: 26
        border.color: "#629bb6c9"
        gradient: Gradient {
            GradientStop { position: 0; color: "#f0223644" }
            GradientStop { position: 1; color: "#f2101f2d" }
        }
        MouseArea { anchors.fill: parent; onClicked: input.forceActiveFocus() }
        Image { x: 24; y: 25; source: "drift.svg"; width: 27; height: 27 }
        TextInput {
            id: input
            x: 67; y: 22; width: parent.width-151; height: 34
            verticalAlignment: TextInput.AlignVCenter
            clip: true; focus: true; color: "#fff8e6"
            font.family: "Adwaita Sans"; font.pixelSize: 21; selectByMouse: true
            selectionColor: "#d4bb74"; selectedTextColor: "#152536"
            Text {
                visible: !input.text && !input.preeditText
                anchors.verticalCenter: parent.verticalCenter; x: 3
                text: "Search apps"; font: input.font; color: "#b4c4cd"
            }
            onTextChanged: results.currentIndex = 0
            onAccepted: overlay.open(results.currentItem?.modelData)
            Keys.onEscapePressed: overlay.visible = false
            Keys.onDownPressed: results.incrementCurrentIndex()
            Keys.onUpPressed: results.decrementCurrentIndex()
        }
        Rectangle {
            anchors.right: parent.right; anchors.rightMargin: 23; y: 26
            height: 25; width: 41; radius: 8; color: "#1dffffff"; border.color: "#2affffff"
            Text { anchors.centerIn: parent; text: "Esc"; font.pixelSize: 13; color: "#d3e4ed" }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: overlay.visible = false }
        }
        Rectangle { x: 20; y: 73; height: 1; width: parent.width-40; color: "#30ffffff" }
        Text {
            x: 26; y: 90; color: "#f3d480"; font.family: "Adwaita Sans"; font.pixelSize: 11
            font.bold: true; font.letterSpacing: 1.8
            text: input.text ? "RESULTS" : "APPLICATIONS"
        }
        ListView {
            id: results
            x: 14; y: 115; width: parent.width-28
            height: Math.max(58, Math.min(348, 58*count, overlay.height-190))
            clip: true; keyNavigationWraps: true
            model: {
                const terms = input.text.toLowerCase().trim().split(/\s+/)
                return overlay.apps.filter(a => {
                    const haystack = [a.name, a.genericName, a.comment, ...a.keywords].join(" ").toLowerCase()
                    return terms.every(t => haystack.includes(t))
                })
            }
            Text {
                anchors.centerIn: parent; color: "#e1eaf1"; visible: !results.count
                font.pixelSize: 16; text: "No matching apps"
            }
            delegate: Item {
                id: row
                required property var modelData
                required property int index
                width: results.width; height: 58
                Rectangle {
                    anchors.fill: parent; anchors.margins: 2; radius: 14
                    color: row.ListView.isCurrentItem ? "#31f0d690" : hover.containsMouse ? "#18ffffff" : "transparent"
                    Image {
                        x: 12; anchors.verticalCenter: parent.verticalCenter
                        source: Quickshell.iconPath(row.modelData.icon || "application-x-executable", "application-x-executable")
                        sourceSize.width: 29; sourceSize.height: 29
                    }
                    Text {
                        x: 54; y: 8; width: parent.width-103; elide: Text.ElideRight
                        font.family: "Adwaita Sans"; color: "#f9f4e8"; font.pixelSize: 16; font.weight: Font.DemiBold
                        text: row.modelData.name
                    }
                    Text {
                        x: 54; y: 28; width: parent.width-103; elide: Text.ElideRight
                        font.family: "Adwaita Sans"; color: "#c3d2da"; font.pixelSize: 13
                        text: row.modelData.comment || row.modelData.genericName || row.modelData.id
                    }
                    Text {
                        visible: row.ListView.isCurrentItem; anchors.right: parent.right; anchors.rightMargin: 18
                        anchors.verticalCenter: parent.verticalCenter
                        text: "↵"; color: "#f3d480"; font.pixelSize: 21
                    }
                    MouseArea {
                        id: hover; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: overlay.open(row.modelData)
                    }
                }
            }
        }
        Text {
            anchors.bottom: parent.bottom; anchors.bottomMargin: 14; x: 27
            font.pixelSize: 12; color: "#bccbd2"; text: "↑ ↓    Select           Enter    Open"
        }
    }
}
