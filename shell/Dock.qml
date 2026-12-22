import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: dock
    WlrLayershell.namespace:"drift-dock"
    anchors.bottom:true
    implicitHeight:88
    exclusiveZone:83
    implicitWidth:Math.min((screen?.width || 1024)-16,720)
    color:"transparent"
    signal apps()
    signal center()
    signal power()
    property var items:[
        ["Apps","\uf00a",Tint.accent,""],
        ["Files","\uf07c",Tint.icon("#81ccff","#146997"),"thunar"],
        ["Firefox","\uf269",Tint.icon("#ffae77","#9e4b1b"),"firefox"],
        ["Editor","\uf044",Tint.icon("#96e6d2","#147465"),"drift-editor"],
        ["Terminal","\uf120",Tint.icon("#d0d9fd","#655095"),"foot"],
        ["Software","\uf290",Tint.icon("#f1afd3","#a64061"),"gnome-software"],
        ["Overview","\uf009",Tint.icon("#95d8ef","#146997"),"overview"],
        ["Settings","\uf013",Tint.icon("#c8b7fc","#655095"),"settings"],
        ["Power","\uf011",Tint.icon("#ffbfac","#a03837"),"power"]]
    Glass {
        height:73; width:parent.width; radius:Tint.panelRadius
        Row {
            x:10; y:5; height:62
            Repeater {
                model:dock.items
                delegate: Rectangle {
                    id:cell
                    required property var modelData
                    width:(dock.width-20)/dock.items.length; height:62
                    color:hot.containsMouse?Tint.hover:"transparent"; radius:Tint.cardRadius
                    Accessible.name:modelData[0]; Accessible.role:Accessible.Button
                    Accessible.onPressAction: cell.activate()
                    Glyph { anchors.horizontalCenter:parent.horizontalCenter; y:hot.containsMouse?1:5; font.pixelSize:30; color:cell.modelData[2]; text:cell.modelData[1]; Behavior on y { NumberAnimation { duration:Tint.motion } } }
                    Text { font.family:Tint.face; anchors.horizontalCenter:parent.horizontalCenter; y:41; text:cell.modelData[0]; color:Tint.text; font.pixelSize:dock.width<630?10:12; font.weight:Font.Medium }
                    MouseArea {
                        id:hot; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor
                        onClicked:cell.activate()
                    }
                    function activate() {
                            const cmd=cell.modelData[3]
                            if (!cmd) dock.apps()
                            else if (cmd==="settings") dock.center()
                            else if (cmd==="power") dock.power()
                            else if (cmd==="overview") Quickshell.execDetached(["niri","msg","action","toggle-overview"])
                            else Quickshell.execDetached([cmd])
                    }
                }
            }
        }
    }
}
