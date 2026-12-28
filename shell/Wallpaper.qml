import QtQuick
import Quickshell.Io
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: sky
    anchors { left: true; right: true; top: true; bottom: true }
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "myos-drift-wallpaper"
    exclusionMode: ExclusionMode.Ignore
    color: "#101d29"
    signal context(real px, real py)
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.RightButton
        onClicked: mouse => sky.context(mouse.x, mouse.y)
    }
    Image {
        anchors.fill: parent
        source: Tint.layout.uri || "file:///usr/share/myos-drift/north-point.png"
        // Decode at output scale instead of keeping a full 4K image on a small display.
        sourceSize: Qt.size(Math.ceil(sky.width * Screen.devicePixelRatio),
                            Math.ceil(sky.height * Screen.devicePixelRatio))
        asynchronous: true
        fillMode: Image.PreserveAspectCrop
        cache: false
        onStatusChanged: if (status === Image.Error) console.warn("Drift wallpaper unavailable")
    }
    Rectangle { anchors.fill:parent; color:Tint.shade }
    required property date stamp
    required property string network
    required property string power
    required property string workspace
    required property int windowCount
    property var positions:({})
    function storePosition(key,x,y) {
        const next=Object.assign({},positions)
        next[key]={x:x,y:y}
        positions=next
        placement.setText(JSON.stringify(next))
    }
    FileView {
        id:placement
        path:Quickshell.env("HOME")+"/.config/drift/widgets.json"
        preload:true; printErrors:false; watchChanges:true; atomicWrites:true
        onFileChanged:reload()
        onLoaded:{
            try {
                const data=JSON.parse(text())
                if(data && typeof data==="object" && !Array.isArray(data)) sky.positions=data
            } catch(e) {console.warn("Could not read widget positions")}
        }
        onSaveFailed:Quickshell.execDetached(["notify-send","Drift","Could not save widget position"])
    }
    component Note:Text {
        font.family:Tint.face; color:Tint.secondary; font.pixelSize:14
        textFormat:Text.PlainText; elide:Text.ElideRight
    }
    WidgetCard {
        surface:sky; keyName:"clock"; preferredX:0.018; preferredY:0.035
        visible:Tint.layout.clockWidget!==false
        width:224; height:126
        Note { x:18; y:15; text:Qt.formatDateTime(sky.stamp,"dddd"); font.weight:Font.DemiBold; color:Tint.accent }
        Note {
            x:16; y:32; font.pixelSize:Tint.layout.clock==="12 hour"?35:42; font.weight:Font.Medium
            text:Qt.formatDateTime(sky.stamp,Tint.layout.clock==="12 hour"?"h:mm AP":"hh:mm"); color:Tint.text
        }
        Note { x:18; y:90; width:192; text:Qt.formatDateTime(sky.stamp,"d MMMM yyyy") }
    }
    WidgetCard {
        surface:sky; keyName:"links"; preferredX:0.018; preferredY:0.035+140/Math.max(1,spanY)
        visible:Tint.layout.linksWidget!==false
        width:224; height:98
        Note { x:16; y:13; text:"Quick launch"; font.weight:Font.DemiBold }
        Row {
            x:14; y:39; spacing:6
            Repeater {
                model:[["Files","drift-files"],["Terminal","drift-terminal"],["Notes","drift-notes"],["Settings","drift-settings"]]
                delegate:Rectangle {
                    required property var modelData
                    width:44; height:44; radius:Tint.buttonRadius
                    color:button.containsMouse?Tint.hover:Tint.chip
                    Accessible.name:modelData[0]; Accessible.role:Accessible.Button
                    Accessible.onPressAction:Quickshell.execDetached(["niri","msg","action","spawn","--",modelData[1]])
                    Image { anchors.centerIn:parent; width:27; height:27; sourceSize:Qt.size(42,42)
                        source:Qt.resolvedUrl("dock-"+parent.modelData[0]+".svg") }
                    MouseArea { id:button; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor
                        onClicked:Quickshell.execDetached(["niri","msg","action","spawn","--",parent.modelData[1]]) }
                }
            }
        }
    }
    WidgetCard {
        surface:sky; keyName:"session"; preferredX:0.98; preferredY:0.035
        visible:Tint.layout.sessionWidget===true
        width:224; height:116
        Note { x:17; y:14; width:168; text:"Workspace   ·   "+sky.workspace; color:Tint.accent; font.weight:Font.DemiBold }
        Note { x:17; y:39; width:190; font.pixelSize:20; color:Tint.text; text:sky.windowCount+(sky.windowCount===1?" window":" windows") }
        Note { x:17; y:80; width:190; text:sky.network+"   /   "+sky.power }
    }
}
