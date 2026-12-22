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
    WlrLayershell.layer:WlrLayer.Bottom
    anchors { top:true; left:true }
    exclusionMode:ExclusionMode.Ignore
    margins { top:Math.max(92,(screen?.height ?? 800)*0.18); left:Math.min(94,(screen?.width ?? 1024)*0.065) }
    color:"transparent"
    implicitWidth:356; implicitHeight:328
    Glass {
        width:350; height:314; radius:29
        gradient: Gradient {
            GradientStop {position:0; color:Tint.fog}
            GradientStop {position:1; color:Tint.quiet}
        }
        Image { x:23; y:20; width:26; height:26; source:Tint.light ? "drift-day.svg" : "drift.svg" }
        Text { font.family:Tint.face; x:58; y:25; text:"MYOS   /   DRIFT"; font.letterSpacing:2; font.pixelSize:12; font.weight:Font.Bold; color:Tint.accent }
        Chip { x:299; y:15; height:30; icon:"\uf00d"; Accessible.name:"Hide welcome"; onHit:welcome.dismiss() }
        Text { font.family:Tint.face; x:23; y:49; text:Qt.formatDateTime(welcome.stamp,"hh:mm"); color:Tint.text; font.pixelSize:62; font.weight:Font.Medium; font.letterSpacing:-2 }
        Text { font.family:Tint.face; x:27; y:130; text:Qt.formatDateTime(welcome.stamp,"dddd, d MMMM"); color:Tint.text; font.pixelSize:18 }
        Text { font.family:Tint.face; x:27; y:164; width:297; wrapMode:Text.Wrap; text:welcome.protectedLogin?"Super + L locks this session. Save files to another drive before shutting down.":"Live session  ·  Save files to another drive before you shut down."; font.pixelSize:14; color:Tint.secondary }
        Chip { x:24; y:220; width:144; height:39; filled:true; icon:"\uf00a"; label:"All apps"; onHit:welcome.apps() }
        Chip { x:179; y:220; width:145; height:39; icon:"\uf1de"; label:"Controls"; onHit:welcome.center() }
        Chip { x:24; y:266; height:34; width:300; label:"Access & languages    ·    Super + U"; onHit:{ welcome.dismiss(); Quickshell.execDetached(["drift-access"]) } }
    }
}
