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
        source: Tint.layout.uri || "file:///usr/share/myos-drift/cove.png"
        // Decode at output scale instead of keeping a full 4K image on a small display.
        sourceSize: Qt.size(Math.ceil(sky.width * Screen.devicePixelRatio),
                            Math.ceil(sky.height * Screen.devicePixelRatio))
        asynchronous: true
        fillMode: Image.PreserveAspectCrop
        cache: false
        onStatusChanged: if (status === Image.Error) console.warn("Drift wallpaper unavailable")
    }
    Rectangle { anchors.fill:parent; color:Tint.shade }
    // Feather the wallpaper edge for white status icons without drawing a bar.
    Rectangle {
        visible: Tint.transparentBar && Tint.layout.bar!==false
        width: parent.width; height: 110
        y: Tint.layout.swap ? parent.height-height : 0
        rotation: Tint.layout.swap ? 180 : 0
        gradient: Gradient {
            GradientStop { position: 0; color: "#85031824" }
            GradientStop { position: 0.32; color: "#69031824" }
            GradientStop { position: 1; color: "#00031824" }
        }
    }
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
        id: dial
        surface:sky; keyName:"clock"
        width:142; height:142
        readonly property bool beside:spanX>=244 && Tint.layout.linksWidget!==false
        preferredX:beside ? 244/spanX : 0
        preferredY:beside || Tint.layout.linksWidget===false ? 0 : 156/Math.max(1,spanY)
        visible:Tint.layout.clockWidget!==false
        gradient:null; color:"transparent"; border.width:0
        Accessible.role:Accessible.StaticText
        Accessible.name:Qt.formatDateTime(sky.stamp,Tint.layout.clock==="12 hour"?"h:mm AP":"hh:mm")
        Canvas {
            anchors.fill:parent
            property color paintColor: dial.moving && !Tint.high ? Tint.text : Tint.accent
            onPaintColorChanged:requestPaint()
            onPaint:{
                const ctx=getContext("2d")
                ctx.clearRect(0,0,width,height)
                ctx.beginPath()
                for(let i=0;i<=240;i++){
                    const a=i*Math.PI/120
                    const r=68+2.6*Math.cos(12*a)
                    ctx.lineTo(71+r*Math.cos(a),71+r*Math.sin(a))
                }
                ctx.closePath()
                ctx.fillStyle=paintColor
                ctx.fill()
            }
        }
        Rectangle {
            x:66; y:37; width:10; height:39; radius:5
            color:Tint.contrast
            transform:Rotation {origin.x:5; origin.y:34; angle:30*sky.stamp.getHours()+sky.stamp.getMinutes()/2}
        }
        Rectangle {
            x:68; y:21; width:6; height:54; radius:3
            color:Tint.high ? Tint.contrast : Qt.alpha(Tint.contrast,0.78)
            transform:Rotation {origin.x:3; origin.y:50; angle:6*sky.stamp.getMinutes()}
        }
        Rectangle { anchors.centerIn:parent; width:7; height:7; radius:4; color:Tint.contrast }
    }
    WidgetCard {
        surface:sky; keyName:"links"; preferredX:0; preferredY:0
        visible:Tint.layout.linksWidget!==false
        width:228; height:142
        radius:Math.min(24,Tint.rounding*1.5)
        Rectangle {
            x:14; y:14; width:48; height:48; radius:24; color:Tint.accent
            Note { anchors.centerIn:parent; text:Qt.formatDateTime(sky.stamp,"d")
                font.pixelSize:22; font.weight:Font.Bold; color:Tint.contrast }
        }
        Note { x:74; y:16; width:132; text:Qt.formatDateTime(sky.stamp,"dddd")
            font.weight:Font.DemiBold; font.pixelSize:17; color:Tint.text }
        Note { x:74; y:39; width:138; text:Qt.formatDateTime(sky.stamp,"MMMM yyyy"); font.pixelSize:13 }
        Note { x:17; y:68; width:196; font.pixelSize:13
            text:sky.workspace+"   ·   "+sky.windowCount+(sky.windowCount===1?" window":" windows") }
        Row {
            x:12; y:92; spacing:4
            Repeater {
                model:[["Files","drift-files"],["Terminal","drift-terminal"],["Notes","drift-notes"],["Settings","drift-settings"]]
                delegate:Rectangle {
                    required property var modelData
                    width:48; height:38; radius:Math.min(19,Tint.rounding)
                    color:button.containsMouse?Tint.hover:Tint.chip
                    Accessible.name:modelData[0]; Accessible.role:Accessible.Button
                    Accessible.onPressAction:Quickshell.execDetached(["niri","msg","action","spawn","--",modelData[1]])
                    Image { anchors.centerIn:parent; width:23; height:23; sourceSize:Qt.size(42,42)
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
