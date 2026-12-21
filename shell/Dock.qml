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
        ["Apps","\uf00a","#ffdb8a",""],
        ["Files","\uf07c","#81ccff","thunar"],
        ["Firefox","\uf269","#ffae77","firefox"],
        ["Editor","\uf044","#96e6d2","featherpad"],
        ["Terminal","\uf120","#d0d9fd","foot"],
        ["Software","\uf290","#f1afd3","gnome-software"],
        ["Overview","\uf009","#95d8ef","overview"],
        ["Settings","\uf013","#c8b7fc","settings"],
        ["Power","\uf011","#ffbfac","power"]]
    Glass {
        height:73; width:parent.width; radius:26
        Row {
            x:10; y:5; height:62
            Repeater {
                model:dock.items
                delegate: Rectangle {
                    id:cell
                    required property var modelData
                    width:(dock.width-20)/dock.items.length; height:62
                    color:hot.containsMouse?"#21ffffff":"transparent"; radius:19
                    Accessible.name:modelData[0]; Accessible.role:Accessible.Button
                    Glyph { anchors.horizontalCenter:parent.horizontalCenter; y:hot.containsMouse?1:5; font.pixelSize:30; color:cell.modelData[2]; text:cell.modelData[1]; Behavior on y { NumberAnimation { duration:110 } } }
                    Text { anchors.horizontalCenter:parent.horizontalCenter; y:41; text:cell.modelData[0]; color:"#ecf4f9"; font.pixelSize:dock.width<630?10:12; font.weight:Font.Medium }
                    MouseArea {
                        id:hot; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor
                        onClicked:{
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
}
