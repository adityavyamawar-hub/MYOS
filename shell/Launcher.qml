import QtQuick
import Quickshell
import Quickshell.Wayland

Sheet {
    id: overlay
    WlrLayershell.namespace:"myos-drift-launcher"
    centered:true; boxWidth:704; boxHeight:558
    readonly property int count: grid.count
    readonly property var apps: DesktopEntries.applications.values.filter(app=>!app.noDisplay && !["org.quickshell","footclient","foot-server"].includes(app.id))
        .sort((a,b)=>a.name.localeCompare(b.name))
    onOpened: { search.clear(); grid.currentIndex=0; search.forceActiveFocus() }
    function open(app) { if (app) { visible=false; app.execute() } }
    Glyph { x:27; y:30; text:"\uf002" }
    TextInput {
        id:search
        x:64; y:19; height:42; width:parent.width-165; color:"#fffdf3"; font.pixelSize:20
        clip:true; verticalAlignment:TextInput.AlignVCenter; selectByMouse:true
        Text { visible:!search.text && !search.preeditText; anchors.verticalCenter:parent.verticalCenter; font:search.font; text:"Search apps"; color:"#c5d8e6" }
        onTextChanged:grid.currentIndex=0
        onAccepted:overlay.open(grid.currentItem?.modelData)
        Keys.onEscapePressed:overlay.visible=false
        Keys.onDownPressed:grid.moveCurrentIndexDown()
        Keys.onUpPressed:grid.moveCurrentIndexUp()
        Keys.onLeftPressed:event=>{ if (text.length) event.accepted=false; else grid.moveCurrentIndexLeft() }
        Keys.onRightPressed:event=>{ if (text.length) event.accepted=false; else grid.moveCurrentIndexRight() }
    }
    Chip { x:parent.width-width-22; y:22; label:"Esc"; onHit:overlay.visible=false }
    Rectangle { x:20; y:75; width:parent.width-40; height:1; color:"#38c0d4e1" }
    GridView {
        id:grid
        x:18; y:86; width:parent.width-36; height:parent.height-y-43; clip:true
        cellWidth:width/Math.max(3,Math.floor(width/124)); cellHeight:102
        model:overlay.apps.filter(a=>[a.name,a.genericName,a.comment,a.id,...(a.keywords||[])].join(" ").toLowerCase().includes(search.text.toLowerCase()))
        delegate: Rectangle {
            id:app
            required property var modelData
            width:grid.cellWidth-4; height:grid.cellHeight-3; radius:18
            color:hot.containsMouse?"#25ffffff":GridView.isCurrentItem?"#30f6d58b":"transparent"
            border.color:GridView.isCurrentItem?"#7bf6d58b":"transparent"
            Image {
                id:icon
                anchors.horizontalCenter:parent.horizontalCenter; y:12
                source:Quickshell.iconPath(app.modelData.icon || "application-x-executable","application-x-executable")
                width:39; height:39; sourceSize.width:42; sourceSize.height:42; fillMode:Image.PreserveAspectFit
            }
            Glyph { visible:icon.status!==Image.Ready; anchors.horizontalCenter:parent.horizontalCenter; y:18; text:"\uf2d0"; font.pixelSize:28 }
            Text { x:3; y:58; width:parent.width-6; horizontalAlignment:Text.AlignHCenter; font.pixelSize:13; font.weight:Font.Medium; wrapMode:Text.Wrap; maximumLineCount:2; elide:Text.ElideRight; textFormat:Text.PlainText; text:app.modelData.name; color:"#eef4fb" }
            MouseArea { id:hot; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor; onClicked:overlay.open(app.modelData) }
        }
        Text { visible:grid.count===0; text:"No matching apps"; color:"#ccdeea"; anchors.centerIn:parent; font.pixelSize:17 }
    }
    Text { anchors.bottom:parent.bottom; anchors.bottomMargin:16; x:27; text:grid.count+" apps    ·    Arrow keys to select    ·    Enter to open"; font.pixelSize:13; color:"#bcd1df" }
}
