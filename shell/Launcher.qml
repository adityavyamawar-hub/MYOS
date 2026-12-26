import QtQuick
import Quickshell
import Quickshell.Wayland

Sheet {
    id: overlay
    WlrLayershell.namespace:"myos-drift-launcher"
    centered:true; boxWidth:704; boxHeight:558
    readonly property int count: grid.count
    readonly property var art: ({
        "drift-files":["Drift Files","\uf07c",Tint.accent],
        "drift-terminal":["Drift Terminal","\uf120",Tint.accent],
        "drift-notes":["Drift Notes","\uf044",Tint.accent],
        "drift-tasks":["Drift Tasks","\uf00c",Tint.accent],
        "drift-pulse":["Drift Pulse","\uf080",Tint.accent],
        "drift-access":["Access & languages","\uf29a",Tint.icon("#94e9df","#086456")],
        "thunar":["Thunar","\uf07c",Tint.icon("#81ccff","#146997")],
        "firefox":["Firefox","\uf269",Tint.icon("#ffae77","#9e4b1b")],
        "featherpad":["Text Editor","\uf044",Tint.icon("#96e6d2","#147465")],
        "foot":["Foot","\uf120",Tint.icon("#d0d9fd","#655095")],
        "org.gnome.Software":["Software","\uf290",Tint.icon("#f1afd3","#a64061")],
        "drift-settings":["Drift Settings","\uf013",Tint.icon("#c8b7fc","#655095")],
        "libreoffice-writer":["Writer","\uf1c2",Tint.icon("#93c9ff","#166e9f")],
        "libreoffice-calc":["Spreadsheets","\uf1c3",Tint.icon("#91ddba","#15674b")],
        "libreoffice-impress":["Slides","\uf1c4",Tint.icon("#ffc298","#964422")],
        "mpv":["Media Player","\uf144",Tint.icon("#d2bbff","#7455ab")],
        "drift-capture":["Screen Capture","\uf030",Tint.icon("#ffbcba","#a03837")],
        "drift-clipboard":["Clipboard","\uf0ea",Tint.icon("#95e2d0","#147465")],
        "drift-wifi":["Wi-Fi & Network","\uf1eb",Tint.icon("#86d8fb","#146997")],
        "blueman-manager":["Bluetooth","\uf293",Tint.icon("#93bfff","#146997")],
        "org.pulseaudio.pavucontrol":["Sound","\uf028",Tint.icon("#fbceb1","#9e4b1b")],
        "drift-history":["Notifications","\uf0f3",Tint.accent],
        "org.gnome.Calculator":["Calculator","\uf1ec",Tint.icon("#cdbdff","#655095")],
        "org.gnome.Evince":["PDF Reader","\uf1c1",Tint.icon("#ffad98","#a03837")],
        "org.xfce.ristretto":["Photos","\uf03e",Tint.icon("#93e6d0","#147465")],
        "org.gnome.FileRoller":["Archives","\uf187",Tint.icon("#e6c19e","#9e4b1b")],
        "xfce4-taskmanager":["System Monitor","\uf080",Tint.icon("#92dbff","#146997")],
        "myos-live-guide":["Live Guide","\uf05a",Tint.accent],
        "drift-defaults":["Default Apps","\uf00a",Tint.accent],
        "libreoffice-draw":["Draw","\uf1fc",Tint.icon("#ffc298","#964422")],
        "libreoffice-math":["Math","\uf12b",Tint.accent],
        "libreoffice-base":["Databases","\uf1c0",Tint.accent],
        "libreoffice-startcenter":["LibreOffice","\uf15c",Tint.accent],
        "nm-connection-editor":["Connections","\uf0ac",Tint.icon("#91dfd1","#147465")],
        "myos-network":["Network Setup","\uf0e8",Tint.icon("#98bafa","#146997")],
        "thunar-settings":["File Preferences","\uf1de",Tint.icon("#c8b7fc","#655095")],
        "thunar-bulk-rename":["Bulk Rename","\uf02c",Tint.icon("#f4bbca","#a64061")],
        "blueman-adapters":["Bluetooth Adapters","\uf294",Tint.icon("#86caff","#146997")]
    })
    function idOf(a) { return a.id.replace(/\.desktop$/, "") }
    function artOf(a) { return art[idOf(a)] || [a.name,"\uf2d0",Tint.accent] }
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
        Accessible.name:"Search applications"
        Accessible.description:grid.currentItem?.modelData.name || "No results"
        x:64; y:19; height:42; width:parent.width-165; color:Tint.text; font.pixelSize:20
        clip:true; verticalAlignment:TextInput.AlignVCenter; selectByMouse:true
        Text { visible:!search.text && !search.preeditText; anchors.verticalCenter:parent.verticalCenter; font:search.font; text:"Search apps"; color:Tint.secondary }
        onTextChanged:grid.currentIndex=0
        onAccepted:overlay.open(grid.currentItem?.modelData)
        Keys.onEscapePressed:overlay.visible=false
        Keys.onDownPressed:grid.moveCurrentIndexDown()
        Keys.onUpPressed:grid.moveCurrentIndexUp()
        Keys.onLeftPressed:event=>{ if (text.length) event.accepted=false; else grid.moveCurrentIndexLeft() }
        Keys.onRightPressed:event=>{ if (text.length) event.accepted=false; else grid.moveCurrentIndexRight() }
    }
    Chip { x:parent.width-width-22; y:22; label:"Esc"; onHit:overlay.visible=false }
    Rectangle { x:20; y:75; width:parent.width-40; height:1; color:Tint.line }
    GridView {
        id:grid
        x:18; y:86; width:parent.width-36; height:parent.height-y-43; clip:true
        cellWidth:width/Math.max(3,Math.floor(width/124)); cellHeight:Math.max(92,Math.floor(height/4))
        model:overlay.apps.filter(a=>[overlay.artOf(a)[0],a.name,a.genericName,a.comment,a.id,...(a.keywords||[])].join(" ").toLowerCase().includes(search.text.toLowerCase()))
        delegate: Rectangle {
            id:app
            Accessible.role: Accessible.Button
            Accessible.name: overlay.artOf(modelData)[0]
            Accessible.onPressAction: overlay.open(modelData)
            required property var modelData
            width:grid.cellWidth-4; height:grid.cellHeight-3; radius:Tint.cardRadius
            color:hot.containsMouse?Tint.hover:GridView.isCurrentItem?Tint.wash:"transparent"
            border.width:GridView.isCurrentItem?2:0
            border.color:GridView.isCurrentItem?Tint.accent:"transparent"
            Rectangle {
                anchors.horizontalCenter:parent.horizontalCenter; y:10
                width:50; height:48; radius:15
                color:Qt.alpha(overlay.artOf(app.modelData)[2],0.13)
                Glyph { anchors.centerIn:parent; font.pixelSize:28; text:overlay.artOf(app.modelData)[1]; color:overlay.artOf(app.modelData)[2] }
            }
            Text { font.family:Tint.face; x:3; y:63; width:parent.width-6; horizontalAlignment:Text.AlignHCenter; font.pixelSize:Tint.large?16:13; font.weight:Font.Medium; wrapMode:Text.Wrap; maximumLineCount:2; elide:Text.ElideRight; textFormat:Text.PlainText; text:overlay.artOf(app.modelData)[0]; color:Tint.text }
            MouseArea { id:hot; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor; onClicked:overlay.open(app.modelData) }
        }
        Text { font.family:Tint.face; visible:grid.count===0; text:"No matching apps"; color:Tint.secondary; anchors.centerIn:parent; font.pixelSize:17 }
    }
    Text { font.family:Tint.face; anchors.bottom:parent.bottom; anchors.bottomMargin:16; x:27; text:grid.count+(grid.count===1?" app":" apps")+"    ·    Scroll for more    ·    Enter to open"; font.pixelSize:13; color:Tint.secondary }
}
