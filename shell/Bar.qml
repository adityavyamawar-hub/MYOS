import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.SystemTray

PanelWindow {
    id: bar
    signal openLauncher()
    signal history()
    signal settings()
    signal stopRecording()
    required property bool recording
    signal home()
    required property int unread
    required property var model
    required property int active
    required property date stamp
    required property string network
    required property string power
    readonly property color accent: Tint.accent
    readonly property bool narrow: width < 1020
    WlrLayershell.namespace: "myos-drift-bar"
    anchors { left: true; top: !Tint.layout.swap; bottom: !!Tint.layout.swap; right: true }
    implicitHeight: 40
    exclusiveZone: 40
    color: "transparent"
    Rectangle {
        anchors.fill: parent
        color: Tint.fog
        Rectangle { width: parent.width; height: 1; y: Tint.layout.swap ? 0 : 39; color: Tint.line }
    }
    component Glass: Item { height: 40 }
    component Label: Text { font.family:Tint.face;
        font.pixelSize: 14; font.weight: Font.Medium
        color: Tint.text; anchors.verticalCenter: parent.verticalCenter
    }
    component Hairline: Rectangle {
        width: 1; height: 17; color: Tint.line; anchors.verticalCenter: parent.verticalCenter
    }
    Glass {
        id: spaces
        x: 2
        width: Math.min(tabs.width + 20, bar.width - status.width - 44)
        Flickable {
            anchors.fill: parent; anchors.leftMargin: 10; anchors.rightMargin: 10
            contentWidth: tabs.width; contentHeight: height; clip: true
            boundsBehavior: Flickable.StopAtBounds
            Row {
                id: tabs
                height: 40; spacing: 5
                Item {
                    id: brand
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: bar.openLauncher()
                    }
                    width: bar.narrow ? 38 : 86; height: parent.height
                    Image { x: 5; anchors.verticalCenter: parent.verticalCenter; width: 25; height: 25; source:Tint.light ? "drift-day.svg" : "drift.svg" }
                    Label { visible: !bar.narrow; x: 37; text: "Drift"; font.weight: Font.Bold; font.pixelSize: 16 }
                }
                Hairline {}
                Item { width: 1; height: 1 }
                Repeater {
                    model: bar.model
                    delegate: Rectangle {
                        id: tab
                        required property var modelData
                        readonly property bool selected: modelData.id === bar.active
                        width: title.width + (bar.narrow ? 19 : 28); height: 36; radius: 6
                        anchors.verticalCenter: parent.verticalCenter
                        Rectangle {
                            width: title.width; height: 2; radius: 1
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: Tint.layout.swap ? 0 : 34
                            visible: tab.selected; color: bar.accent
                        }
                        color: hit.containsMouse ? Tint.hover : "transparent"
                        Behavior on color { ColorAnimation { duration:Tint.motion } }
                        Label {
                            id: title; anchors.horizontalCenter: parent.horizontalCenter
                            text: bar.narrow ? tab.modelData.idx : tab.modelData.name || tab.modelData.idx
                            color: tab.selected ? Tint.accent : Tint.text
                            font.weight: tab.selected ? Font.Bold : Font.Medium
                        }
                        MouseArea {
                            id: hit; anchors.fill: parent; hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Quickshell.execDetached(["niri","msg","action","focus-workspace",String(tab.modelData.idx)])
                        }
                    }
                }
            }
        }
    }
    Glass {
        anchors.horizontalCenter: parent.horizontalCenter
        width: dates.width + 36
        MouseArea { anchors.fill:parent; cursorShape:Qt.PointingHandCursor; onClicked:bar.home() }
        visible: bar.width >= 700 && x > spaces.x + spaces.width + 8 && x+width+8 < status.x
        Row {
            id: dates; anchors.centerIn: parent; spacing: 14; height: parent.height
            Label { visible: !bar.narrow && Tint.layout.date!==false; color: Tint.secondary; text: Qt.formatDateTime(bar.stamp,"ddd, d MMM") }
            Hairline { visible: !bar.narrow }
            Label { text: Qt.formatDateTime(bar.stamp,Tint.layout.seconds?"hh:mm:ss":"hh:mm"); font.pixelSize: 16; font.weight: Font.Bold }
        }
    }
    Glass {
        id: status; anchors.right: parent.right; anchors.rightMargin: 2
        width: indicators.width + 32
        MouseArea { anchors.fill:parent; cursorShape:Qt.PointingHandCursor; onClicked:bar.settings() }
        Row {
            id: indicators; anchors.centerIn: parent; spacing:Tint.gap; height: parent.height
            Row {
                id: tray; spacing: 7; height: parent.height; visible: entries.count > 0
                Repeater {
                    id: entries
                    model: SystemTray.items
                    delegate: Item {
                        id: entry
                        required property var modelData
                        width: 26; height: 32; anchors.verticalCenter: parent.verticalCenter
                        Rectangle { anchors.centerIn:parent; width:24; height:24; radius:8; color:"#d2e0eaf1" }
                        Image { source: entry.modelData.icon; anchors.centerIn: parent; sourceSize.width: 19; sourceSize.height: 19 }
                        MouseArea {
                            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                            onClicked: mouse => {
                                const item = entry.modelData
                                if ((mouse.button === Qt.RightButton || item.onlyMenu) && item.hasMenu) {
                                    const p = entry.mapToItem(bar.contentItem,0,entry.height)
                                    item.display(bar,p.x,p.y)
                                } else if (mouse.button === Qt.MiddleButton) item.secondaryActivate()
                                else if (mouse.button === Qt.LeftButton) item.activate()
                            }
                        }
                    }
                }
            }
            Hairline { visible: tray.visible }
            Chip { visible:bar.recording; anchors.verticalCenter:parent.verticalCenter; height:30; icon:"\uf04d"; label:"REC"; tone:Tint.danger; filled:true; Accessible.name:"Stop recording"; onHit:bar.stopRecording() }
            Chip {
                anchors.verticalCenter: parent.verticalCenter
                icon: "\uf0f3"
                label: bar.unread ? String(bar.unread) : ""
                height:31; filled:false; onHit:bar.history()
            }
            Row {
                height: parent.height; spacing:Tint.step
                Image { source:Tint.light ? "network-day.svg" : "network.svg"; anchors.verticalCenter: parent.verticalCenter; width: 18; height: 18 }
                Label { text: bar.network }
            }
            Hairline {}
            Row {
                height: parent.height; spacing: 6
                Image { source:Tint.light ? "power-day.svg" : "power.svg"; anchors.verticalCenter: parent.verticalCenter; width: 18; height: 18 }
                Label { text: bar.power }
            }
            Glyph { text:"\uf1de"; anchors.verticalCenter:parent.verticalCenter; font.pixelSize:16 }
            Label { visible: bar.width < 700; text: Qt.formatDateTime(bar.stamp,Tint.layout.seconds?"hh:mm:ss":"hh:mm"); font.weight: Font.Bold }
        }
    }
}
