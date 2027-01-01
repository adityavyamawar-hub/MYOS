import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.SystemTray

PanelWindow {
    id: bar
    signal context(real px, real py)
    readonly property int thickness: Tint.layout.barSize === "Roomy" ? 44 : Tint.layout.barSize === "Compact" ? 30 : 34
    readonly property string clockFormat: (Tint.layout.seconds ? "hh:mm:ss" : "hh:mm") + (Tint.layout.clock === "12 hour" ? " AP" : "")
    readonly property var shortcuts: ({"Files":["drift-files","\uf07b"], "Terminal":["drift-terminal","\uf120"],
                                      "Pulse":["drift-pulse","\uf201"], "Settings":["drift-settings","\uf013"]})
    readonly property var shortcut: shortcuts[Tint.layout.shortcut] || null
    signal openLauncher()
    signal history()
    signal settings()
    signal stopRecording()
    required property bool recording
    signal home()
    signal board()
    property var focusedWindow: null
    required property var levels
    readonly property var order:Tint.layout.modules || ["tray","alerts","map","audio","network","power"]
    readonly property var enabledModules:order.filter(k=>{
        if (Tint.layout[k]===false) return false
        if (k==="tray") return SystemTray.items.values.length>0
        if (k==="audio") return levels.volume>=0
        return true
    })
    required property int unread
    required property var model
    required property int active
    required property date stamp
    required property string network
    required property string power
    readonly property color ink: Tint.transparentBar ? "#ffffff" : Tint.text
    readonly property color accent: Tint.transparentBar && Tint.light ? "#a6fff0" : Tint.accent
    readonly property bool narrow: width < 1020
    WlrLayershell.namespace: "myos-drift-bar"
    anchors { left: true; top: !Tint.layout.swap; bottom: !!Tint.layout.swap; right: true }
    implicitHeight: thickness
    exclusiveZone: thickness
    color: "transparent"
    Rectangle {
        anchors.fill: parent
        visible: !Tint.transparentBar
        color: Tint.solid ? Tint.raised : Qt.alpha(Tint.base,Tint.clearGlass?0.62:0.76)
        Rectangle { width: parent.width; height: 1; y: Tint.layout.swap ? 0 : bar.thickness-1; color: Tint.line }
    }
    // Behind the tray so its own right-click menus retain priority.
    MouseArea {
        anchors.fill: parent; acceptedButtons: Qt.RightButton
        onClicked: mouse => bar.context(mouse.x, Tint.layout.swap ? bar.screen.height - bar.height - 302 : bar.height + 5)
    }
    component Glass: Item { height: bar.thickness }
    component Label: Text { font.family:Tint.face;
        font.pixelSize: 14; font.weight: Font.Medium
        color: bar.ink; anchors.verticalCenter: parent.verticalCenter
    }
    component Hairline: Rectangle {
        width: 1; height: 17; color: Tint.transparentBar ? "#55ffffff" : Tint.line; anchors.verticalCenter: parent.verticalCenter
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
                height: bar.thickness; spacing: 5
                Item {
                    id: brand
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: bar.openLauncher()
                    }
                    width: bar.narrow ? 36 : 76; height: parent.height
                    Image { x: 5; anchors.verticalCenter: parent.verticalCenter; width: 21; height: 21; source:!Tint.transparentBar && Tint.light ? "drift-day.svg" : "drift.svg" }
                    Label { visible: !bar.narrow; x: 32; text: "Drift"; font.weight: Font.Bold; font.pixelSize: 14 }
                }
                Item {
                    visible: bar.shortcut !== null
                    width: 32; height: parent.height
                    Glyph { color:bar.ink; anchors.centerIn: parent; font.pixelSize: 16; text: bar.shortcut ? bar.shortcut[1] : "" }
                    Accessible.role: Accessible.Button
                    Accessible.name: Tint.layout.shortcut || ""
                    Accessible.onPressAction: if (bar.shortcut) Quickshell.execDetached(["niri","msg","action","spawn","--",bar.shortcut[0]])
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: if (bar.shortcut) Quickshell.execDetached(["niri","msg","action","spawn","--",bar.shortcut[0]])
                    }
                }
                Hairline { visible: Tint.layout.workspaces !== false }
                Item { width: 1; height: 1 }
                Repeater {
                    model: Tint.layout.workspaces === false ? [] : bar.model
                    delegate: Rectangle {
                        id: tab
                        required property var modelData
                        readonly property bool selected: modelData.id === bar.active
                        width: title.width + (bar.narrow ? 16 : 19); height: bar.thickness-8; radius: Math.min(height/2,Tint.rounding)
                        anchors.verticalCenter: parent.verticalCenter
                        Rectangle {
                            width: title.width; height: 2; radius: 1
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: Tint.layout.swap ? 0 : tab.height-2
                            visible: tab.selected && Tint.high; color: bar.accent
                        }
                        Rectangle {
                            anchors.horizontalCenter:parent.horizontalCenter
                            visible:!tab.selected && tab.modelData.active_window_id != null
                            y:Tint.layout.swap ? 0 : tab.height-4
                            width:4; height:4; radius:2; color:Tint.transparentBar ? bar.ink : Tint.secondary
                        }
                        color: hit.containsMouse ? Tint.hover : selected ? (Tint.transparentBar ? "#32ffffff" : Tint.wash) : "transparent"
                        Behavior on color { ColorAnimation { duration:Tint.motion } }
                        Label {
                            id: title; anchors.horizontalCenter: parent.horizontalCenter
                            text: bar.narrow ? tab.modelData.idx : tab.modelData.name || tab.modelData.idx
                            color: tab.selected ? bar.accent : bar.ink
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
        visible: Tint.layout.showClock!==false && bar.width >= 700 && x > spaces.x + spaces.width + 8 && x+width+8 < status.x
        Row {
            id: dates; anchors.centerIn: parent; spacing: 9; height: parent.height
            Label { visible: !bar.narrow && Tint.layout.date!==false; color: Tint.transparentBar ? bar.ink : Tint.secondary; text: Qt.formatDateTime(bar.stamp,"ddd, d MMM") }
            Hairline { visible: !bar.narrow && Tint.layout.date !== false }
            Label { text: Qt.formatDateTime(bar.stamp,bar.clockFormat); font.pixelSize: 14; font.weight: Font.Bold }
        }
    }
    Glass {
        id: status; anchors.right: parent.right; anchors.rightMargin: 2
        width: indicators.width + 32
        MouseArea { anchors.fill:parent; cursorShape:Qt.PointingHandCursor; onClicked:bar.settings() }
        Row {
            id: indicators; anchors.centerIn: parent; spacing:6; height: parent.height
            Chip { ink:bar.ink;
                visible: !!bar.focusedWindow && bar.width >= 760 && Tint.layout.map!==false
                height:26; size:13
                label:bar.focusedWindow?.is_floating ? "Tile" : "Float"
                Accessible.name:label+" focused window"
                onHit:if (bar.focusedWindow)
                    Quickshell.execDetached(["niri","msg","action","toggle-window-floating","--id",String(bar.focusedWindow.id)])
            }
            Chip { visible:bar.recording; anchors.verticalCenter:parent.verticalCenter; height:30; icon:"\uf04d"; label:"REC"; tone:Tint.danger; filled:true; Accessible.name:"Stop recording"; onHit:bar.stopRecording() }
            Repeater {
                model:bar.enabledModules
                delegate:Loader {
                    required property string modelData
                    anchors.verticalCenter:parent.verticalCenter
                    sourceComponent:({
                        tray:trayModule,alerts:alertModule,map:mapModule,
                        audio:audioModule,network:networkModule,power:powerModule
                    })[modelData] || null
                }
            }
            Glyph { color:bar.ink; text:"\uf1de"; anchors.verticalCenter:parent.verticalCenter; font.pixelSize:16 }
            Label { visible: Tint.layout.showClock!==false && bar.width < 700; text: Qt.formatDateTime(bar.stamp,bar.clockFormat); font.weight: Font.Bold }
        }
    }
    Component { id:trayModule
            Row {
                id: tray; spacing: 7; height:bar.thickness
                Repeater {
                    id: entries
                    model: SystemTray.items
                    delegate: Item {
                        id: entry
                        required property var modelData
                        width: 22; height: 28; anchors.verticalCenter: parent.verticalCenter
                        Rectangle { anchors.centerIn:parent; width:20; height:20; radius:5; color:"#d2e0eaf1" }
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
    }
    Component {
        id:alertModule
        Chip { ink:bar.ink;
            icon:"\uf0f3";label:bar.unread ? String(bar.unread) : ""
            Accessible.name:"Notifications";height:26; border.width:0; color:"transparent"
            onHit:bar.history()
        }
    }
    Component {
        id:mapModule
        Chip { ink:bar.ink; icon:"\uf009"; Accessible.name:"Workspace map";height:26; border.width:0; color:"transparent"; onHit:bar.board() }
    }
    Component {
        id:audioModule
        Chip { ink:bar.ink;
            icon:bar.levels.muted?"\uf026":"\uf028"; height:26; border.width:0; color:"transparent"
            Accessible.name:"Sound"; onHit:bar.settings()
        }
    }
    Component {
        id:networkModule
        Row {
            height:bar.thickness; spacing:Tint.step
            Image { source:!Tint.transparentBar && Tint.light ? "network-day.svg" : "network.svg"; anchors.verticalCenter:parent.verticalCenter; width:18; height:18 }
            Label { visible:bar.width>=1200; text:bar.network }
        }
    }
    Component {
        id:powerModule
        Row {
            height:bar.thickness; spacing:6
            Image { source:!Tint.transparentBar && Tint.light ? "power-day.svg" : "power.svg"; anchors.verticalCenter:parent.verticalCenter; width:18; height:18 }
            Label { text:bar.power }
        }
    }
}
