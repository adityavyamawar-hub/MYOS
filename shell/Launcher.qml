import QtQuick
import Quickshell
import Quickshell.Wayland

Sheet {
    id: overlay
    WlrLayershell.namespace:"myos-drift-launcher"
    centered:true; boxWidth:796; boxHeight:554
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
        "drift-store":["App Store","\uf290",Tint.icon("#f1afd3","#a64061")],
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
    property int section: 0
    readonly property var groups: [
        ["All apps","\uf00a",""],
        ["Workspace","\uf108","drift-"],
        ["Office","\uf15c","Office|libreoffice|drift-(notes|tasks)|featherpad"],
        ["Media","\uf03e","AudioVideo|Graphics|Photography|mpv|ristretto"],
        ["Internet","\uf0ac","Network|WebBrowser|firefox"],
        ["System","\uf013","System|Settings|Utility|drift-(terminal|settings|pulse)"]
    ]
    readonly property var icons: ({"drift-files":"Files","drift-terminal":"Terminal",
        "drift-notes":"Notes","drift-tasks":"Tasks","drift-pulse":"Pulse",
        "drift-store":"App Store","drift-settings":"Settings","featherpad":"Editor","org.gnome.Software":"Software"})
    function sourceFor(a) {
        const icon=icons[idOf(a)]
        if (icon) return Qt.resolvedUrl("dock-"+icon+(Tint.light && icon==="Editor"?"-day":"")+".svg")
        return a.icon ? Quickshell.iconPath(a.icon,true) : ""
    }
    function pick(i) {
        section=i
        search.clear()
        grid.currentIndex=0
        grid.positionViewAtBeginning()
        search.forceActiveFocus()
    }
    onOpened: pick(0)
    function open(app) { if (app) { visible=false; app.execute() } }
    Rectangle {
        x:16; y:16; height:48; width:parent.width-32; radius:13
        color:Tint.chip; border.color:search.activeFocus?Tint.accent:Tint.line
        Glyph { x:16; anchors.verticalCenter:parent.verticalCenter; text:"\uf002"; color:Tint.secondary }
        TextInput {
            id:search
            Accessible.name:"Search applications"
            Accessible.description:grid.currentItem?.modelData.name || "No results"
            x:48; height:parent.height; width:parent.width-128
            color:Tint.text; font.family:Tint.face; font.pixelSize:18
            clip:true; verticalAlignment:TextInput.AlignVCenter; selectByMouse:true
            Text { visible:!search.text && !search.preeditText; anchors.verticalCenter:parent.verticalCenter; font:search.font; text:"Search all applications"; color:Tint.secondary }
            onTextChanged: { if (text.length) overlay.section=0; grid.currentIndex=0; grid.positionViewAtBeginning() }
            onAccepted:overlay.open(grid.currentItem?.modelData)
            Keys.onEscapePressed:overlay.visible=false
            Keys.onDownPressed:grid.moveCurrentIndexDown()
            Keys.onUpPressed:grid.moveCurrentIndexUp()
            Keys.onLeftPressed:event=>{ if (text.length) event.accepted=false; else grid.moveCurrentIndexLeft() }
            Keys.onRightPressed:event=>{ if (text.length) event.accepted=false; else grid.moveCurrentIndexRight() }
            Keys.onPressed:event=>{
                if (event.key===Qt.Key_Tab && (event.modifiers & Qt.ControlModifier)) {
                    overlay.pick((overlay.section+1)%overlay.groups.length)
                    event.accepted=true
                }
            }
        }
        Chip { x:parent.width-width-8; y:8; height:32; label:search.text?"Clear":"Esc"; onHit:{ if(search.text) overlay.pick(0); else overlay.visible=false } }
    }
    Column {
        id:rail
        x:14; y:86; spacing:4; width:parent.width<620?48:156
        Repeater {
            model:overlay.groups
            delegate: Rectangle {
                required property var modelData
                required property int index
                readonly property bool chosen:overlay.section===index
                width:rail.width; height:Math.min(43,(grid.height-24)/6); radius:10
                color:chosen?Tint.wash:hit.containsMouse?Tint.hover:"transparent"
                Accessible.role:Accessible.Button
                Accessible.name:modelData[0]
                Accessible.onPressAction:overlay.pick(index)
                Glyph { x:15; anchors.verticalCenter:parent.verticalCenter; text:parent.modelData[1]; color:parent.chosen?Tint.accent:Tint.secondary; font.pixelSize:16 }
                Text { visible:rail.width>50; x:45; anchors.verticalCenter:parent.verticalCenter; text:parent.modelData[0]; color:parent.chosen?Tint.accent:Tint.text; font.family:Tint.face; font.pixelSize:Tint.large?16:14; font.weight:Font.Medium }
                MouseArea { id:hit; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor; onClicked:overlay.pick(parent.index) }
            }
        }
    }
    Rectangle { x:rail.x+rail.width+12; y:82; width:1; height:grid.height; color:Tint.line }
    GridView {
        id:grid
        x:rail.width+40; y:82; width:parent.width-x-15; height:parent.height-y-55; clip:true
        cellWidth:width/Math.max(1,Math.floor(width/(Tint.large?138:116)))
        cellHeight:Math.max(Tint.large?116:100,Math.floor(height/4))
        model:{
            const words=search.text.trim().toLowerCase().split(/\s+/)
            const category=new RegExp(overlay.groups[overlay.section][2],"i")
            return overlay.apps.filter(a=>{
                if (!category.test(overlay.idOf(a)+" "+(a.categories||[]))) return false
                const haystack=[overlay.artOf(a)[0],a.name,a.genericName,a.comment,a.id,...(a.keywords||[])].join(" ").toLowerCase()
                return words.every(word=>haystack.includes(word))
            })
        }
        delegate: Rectangle {
            id:app
            Accessible.role: Accessible.Button
            Accessible.name: overlay.artOf(modelData)[0]
            Accessible.onPressAction: overlay.open(modelData)
            required property var modelData
            width:grid.cellWidth-5; height:grid.cellHeight-4; radius:13
            color:hot.containsMouse?Tint.hover:GridView.isCurrentItem?Tint.wash:"transparent"
            border.width:GridView.isCurrentItem?1:0
            border.color:Tint.accent
            Image {
                id:artwork; anchors.horizontalCenter:parent.horizontalCenter; y:9
                source:overlay.sourceFor(app.modelData); sourceSize:Qt.size(64,64)
                width:46; height:46; fillMode:Image.PreserveAspectFit
            }
            Glyph { anchors.centerIn:artwork; visible:artwork.status!==Image.Ready; font.pixelSize:32; text:overlay.artOf(app.modelData)[1]; color:overlay.artOf(app.modelData)[2] }
            Text { font.family:Tint.face; x:3; y:60; width:parent.width-6; horizontalAlignment:Text.AlignHCenter; font.pixelSize:Tint.large?16:13; font.weight:Font.Medium; wrapMode:Text.Wrap; maximumLineCount:2; elide:Text.ElideRight; textFormat:Text.PlainText; text:overlay.artOf(app.modelData)[0]; color:Tint.text }
            MouseArea { id:hot; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor; onClicked:overlay.open(app.modelData) }
        }
        Text { visible:grid.count===0; text:"No matching apps"; color:Tint.secondary; anchors.centerIn:parent; font.pixelSize:17 }
    }
    Rectangle { x:18; y:parent.height-48; width:parent.width-36; height:1; color:Tint.line }
    Text { x:24; y:parent.height-33; width:parent.width-212; elide:Text.ElideRight; textFormat:Text.PlainText
        text:grid.currentItem?.modelData.comment || grid.currentItem?.modelData.name || "Try a different search"
        color:Tint.secondary; font.family:Tint.face; font.pixelSize:13 }
    Text { anchors.right:parent.right; anchors.rightMargin:22; y:parent.height-33
        text:grid.count+(grid.count===1?" app":" apps")+"    ·    Enter to open"; color:Tint.text; font.family:Tint.face; font.pixelSize:13 }
}
