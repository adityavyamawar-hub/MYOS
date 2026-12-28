import QtQuick
import Quickshell
import Quickshell.Wayland

// Niri puts this non-interactive surface behind all workspace previews.
// Two stages of linear filtering also work with Qt's software renderer.
PanelWindow {
    id: backdrop
    anchors { top:true; bottom:true; left:true; right:true }
    WlrLayershell.namespace:"myos-drift-backdrop"
    WlrLayershell.layer:WlrLayer.Background
    exclusionMode:ExclusionMode.Ignore
    mask:Region {}
    color:Tint.sea
    Image {
        anchors.fill:parent
        source: Tint.layout.uri || "file:///usr/share/myos-drift/north-point.png"
        readonly property int samples: Tint.layout.overviewBlur==="Soft" ? 64 : Tint.layout.overviewBlur==="Strong" ? 16 : 32
        sourceSize:Qt.size(samples,Math.max(8,Math.round(samples*height/Math.max(1,width))))
        fillMode: Image.PreserveAspectCrop
        smooth:true; asynchronous:true; cache:false
    }
    Rectangle { anchors.fill:parent; color:Tint.light ? "#33526878" : "#55051220" }
}
