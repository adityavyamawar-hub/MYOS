import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: welcome
    required property date stamp
    required property bool protectedLogin
    signal dismiss()
    signal apps()
    signal center()
    WlrLayershell.namespace:"drift-home"
    WlrLayershell.layer:WlrLayer.Overlay
    WlrLayershell.keyboardFocus:WlrKeyboardFocus.Exclusive
    anchors { top:true; left:true; right:true; bottom:true }
    exclusionMode:ExclusionMode.Ignore
    color:"transparent"
    onVisibleChanged: if (visible) { offset=0; calendar.forceActiveFocus() }
    MouseArea { anchors.fill:parent; onClicked:welcome.dismiss() }
    property int offset: 0
    readonly property date month: new Date(stamp.getFullYear(),stamp.getMonth()+offset,1)
    Glass {
        id:calendar; width:302; height:338
        anchors.horizontalCenter:parent.horizontalCenter
        y:Tint.layout.swap ? parent.height-height-46 : 46
        Keys.onEscapePressed:welcome.dismiss()
        Keys.onLeftPressed:welcome.offset--
        Keys.onRightPressed:welcome.offset++
        MouseArea { anchors.fill:parent }
        Text {
            x:18; y:16; text:Qt.formatDate(welcome.month,"MMMM yyyy")
            font.family:Tint.face; font.pixelSize:17; font.weight:Font.DemiBold; color:Tint.text
        }
        Row {
            x:193; y:10; spacing:2
            Chip { width:32; height:30; icon:"\uf104"; Accessible.name:"Previous month"; onHit:welcome.offset-- }
            Chip { width:32; height:30; icon:"\uf105"; Accessible.name:"Next month"; onHit:welcome.offset++ }
            Chip { width:32; height:30; icon:"\uf00d"; Accessible.name:"Hide calendar"; onHit:welcome.dismiss() }
        }
        Grid {
            x:18; y:50; columns:7
            Repeater {
                model:49
                delegate: Rectangle {
                    required property int index
                    readonly property int day: index-6-(welcome.month.getDay()+6)%7
                    readonly property bool today: index>=7 && welcome.offset===0 && day===welcome.stamp.getDate()
                    width:38; height:29; radius:9
                    color:today?Tint.accent:"transparent"
                    Text {
                        anchors.centerIn:parent; font.family:Tint.face; font.pixelSize:13
                        color:parent.today?Tint.contrast:parent.index<7?Tint.secondary:Tint.text
                        text:parent.index<7?"MTWTFSS"[parent.index]:
                            parent.day>0 && parent.day<=new Date(welcome.month.getFullYear(),welcome.month.getMonth()+1,0).getDate()?String(parent.day):""
                    }
                }
            }
        }
        Row {
            x:20; y:260; spacing:6
            Chip { width:84; height:32; label:"Today"; onHit:welcome.offset=0 }
            Chip { width:78; height:32; label:"Apps"; onHit:welcome.apps() }
            Chip { width:88; height:32; label:"Controls"; onHit:welcome.center() }
        }
        Text {
            anchors.horizontalCenter:parent.horizontalCenter; y:306; color:Tint.secondary
            font.family:Tint.face; font.pixelSize:12
            text:welcome.protectedLogin?"Super + L to lock":"Live session · Save work externally"
        }
    }
}
