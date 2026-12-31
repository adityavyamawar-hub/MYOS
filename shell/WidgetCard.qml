import QtQuick
import Quickshell

Glass {
    id:card
    required property string keyName
    required property real preferredX
    required property real preferredY
    required property var surface
    property bool moving:false
    property real offsetX:0
    property real offsetY:0
    readonly property var pos:surface.positions[keyName]
    readonly property int insetX:Tint.layout.side==="Left"?88:20
    readonly property int insetY:Tint.layout.swap ? (Tint.layout.labels?120:90) : 54
    readonly property real spanX:Math.max(0,parent.width-width-insetX-(Tint.layout.side==="Right"?88:20))
    readonly property real spanY:Math.max(0,parent.height-height-insetY-(Tint.layout.swap?64:Tint.layout.labels?120:90))
    readonly property real u:pos && Number.isFinite(pos.x) ? pos.x : preferredX
    readonly property real v:pos && Number.isFinite(pos.y) ? pos.y : preferredY
    x:Math.round(insetX+Math.min(spanX,Math.max(0,u*spanX+offsetX)))
    y:Math.round(insetY+Math.min(spanY,Math.max(0,v*spanY+offsetY)))
    z:moving?9:0
    border.color:moving ? Tint.accent : Tint.rim
    property bool locked:Tint.layout.lockWidgets===true
    MouseArea {
        id:handle
        anchors.fill:parent
        enabled:!card.locked; hoverEnabled:true
        acceptedButtons:Qt.LeftButton
        cursorShape:pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
        property point start
        onPressed:mouse=>{
            start=mapToItem(card.parent,mouse.x,mouse.y)
            card.moving=true
        }
        onPositionChanged:mouse=>{
            if (!pressed) return
            const now=mapToItem(card.parent,mouse.x,mouse.y)
            card.offsetX=now.x-start.x
            card.offsetY=now.y-start.y
        }
        function clearDrag() {
            card.moving=false
            card.offsetX=0
            card.offsetY=0
        }
        onReleased:{
            if (Math.abs(card.offsetX)+Math.abs(card.offsetY)>3)
                card.surface.storePosition(card.keyName,card.spanX?(card.x-card.insetX)/card.spanX:0,
                                                         card.spanY?(card.y-card.insetY)/card.spanY:0)
            clearDrag()
        }
        onCanceled:clearDrag()
    }
    Grid {
        x:parent.width-26; y:13; columns:2; spacing:2
        visible:!card.locked && handle.containsMouse && keyName!=="clock"
        Repeater {
            model:6
            Rectangle { width:3; height:3; radius:1.5; color:card.moving?Tint.accent:Tint.secondary }
        }
    }
}
