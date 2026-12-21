import QtQuick
import Quickshell
import Quickshell.Wayland

Sheet {
    id: overlay
    WlrLayershell.namespace:"myos-drift-launcher"
    centered:true; boxWidth:704; boxHeight:558
    readonly property int count: grid.count
    readonly property var art: ({
        "thunar":["Files","\uf07c","#81ccff"],
        "firefox":["Firefox","\uf269","#ffae77"],
        "featherpad":["Text Editor","\uf044","#96e6d2"],
        "foot":["Terminal","\uf120","#d0d9fd"],
        "org.gnome.Software":["Software","\uf290","#f1afd3"],
        "drift-settings":["Drift Settings","\uf013","#c8b7fc"],
        "drift-capture":["Screen Capture","\uf030","#ffbcba"],
        "drift-clipboard":["Clipboard","\uf0ea","#95e2d0"],
        "drift-wifi":["Wi-Fi & Network","\uf1eb","#86d8fb"],
        "blueman-manager":["Bluetooth","\uf293","#93bfff"],
        "org.pulseaudio.pavucontrol":["Sound","\uf028","#fbceb1"],
        "drift-history":["Notifications","\uf0f3","#ffda83"],
        "org.gnome.Calculator":["Calculator","\uf1ec","#cdbdff"],
        "org.gnome.Evince":["PDF Reader","\uf1c1","#ffad98"],
        "org.xfce.ristretto":["Photos","\uf03e","#93e6d0"],
        "org.gnome.FileRoller":["Archives","\uf187","#e6c19e"],
        "xfce4-taskmanager":["System Monitor","\uf080","#92dbff"],
        "myos-live-guide":["Live Guide","\uf05a","#f3da8d"],
        "nm-connection-editor":["Connections","\uf0ac","#91dfd1"],
        "myos-network":["Network Setup","\uf0e8","#98bafa"],
        "thunar-settings":["File Preferences","\uf1de","#c8b7fc"],
        "thunar-bulk-rename":["Bulk Rename","\uf02c","#f4bbca"],
        "blueman-adapters":["Bluetooth Adapters","\uf294","#86caff"]
    })
    function idOf(a) { return a.id.replace(/\.desktop$/, "") }
    function artOf(a) { return art[idOf(a)] || [a.name,"\uf2d0","#f7da90"] }
    function rank(a) {
        const n=Object.keys(art).indexOf(idOf(a))
        return n<0 ? 99 : n
    }
    readonly property var apps: DesktopEntries.applications.values.filter(a=>!a.noDisplay && !["org.quickshell","footclient","foot-server"].includes(idOf(a)))
        .sort((a,b)=>rank(a)-rank(b) || a.name.localeCompare(b.name))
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
        cellWidth:width/Math.max(3,Math.floor(width/124)); cellHeight:Math.max(92,Math.floor(height/4))
        model:overlay.apps.filter(a=>[overlay.artOf(a)[0],a.name,a.genericName,a.comment,a.id,...(a.keywords||[])].join(" ").toLowerCase().includes(search.text.toLowerCase()))
        delegate: Rectangle {
            id:app
            required property var modelData
            width:grid.cellWidth-4; height:grid.cellHeight-3; radius:18
            color:hot.containsMouse?"#25ffffff":GridView.isCurrentItem?"#30f6d58b":"transparent"
            border.color:GridView.isCurrentItem?"#7bf6d58b":"transparent"
            Rectangle {
                anchors.horizontalCenter:parent.horizontalCenter; y:10
                width:50; height:48; radius:15
                color:Qt.alpha(overlay.artOf(app.modelData)[2],0.13)
                Glyph { anchors.centerIn:parent; font.pixelSize:28; text:overlay.artOf(app.modelData)[1]; color:overlay.artOf(app.modelData)[2] }
            }
            Text { x:3; y:63; width:parent.width-6; horizontalAlignment:Text.AlignHCenter; font.pixelSize:13; font.weight:Font.Medium; wrapMode:Text.Wrap; maximumLineCount:2; elide:Text.ElideRight; textFormat:Text.PlainText; text:overlay.artOf(app.modelData)[0]; color:"#eef4fb" }
            MouseArea { id:hot; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor; onClicked:overlay.open(app.modelData) }
        }
        Text { visible:grid.count===0; text:"No matching apps"; color:"#ccdeea"; anchors.centerIn:parent; font.pixelSize:17 }
    }
    Text { anchors.bottom:parent.bottom; anchors.bottomMargin:16; x:27; text:grid.count+(grid.count===1?" app":" apps")+"    ·    Scroll for more    ·    Enter to open"; font.pixelSize:13; color:"#bcd1df" }
}
