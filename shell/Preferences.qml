import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Mpris
import Quickshell.Services.SystemTray

Sheet {
    id: prefs
    centered: true
    boxWidth: 838
    boxHeight: 566
    WlrLayershell.namespace: "drift-preferences"
    required property var controls
    required property var levels
    required property string power
    required property bool protectedLogin
    signal quick(string name)
    signal recording(bool value)
    property var dataSet: ({})
    property string problem: ""
    property string target: ""
    property bool sleepPrompt: false
    property int pageIndex: 0
    readonly property var sections: [
        ["devices","Connections","\uf1eb"], ["sound","Sound & media","\uf028"],
        ["display","Displays","\uf108"], ["appearance","Appearance","\uf1fc"],
        ["keyboard","Keyboard","\uf11c"], ["power","Power","\uf0e7"],
        ["capture","Capture","\uf030"], ["clipboard","Clipboard","\uf0ea"],
        ["defaults","Default apps","\uf00a"]
    ]
    readonly property string page: sections[pageIndex][0]
    readonly property var displays: dataSet.outputs || []
    readonly property var output: displays.find(d => d.name === target) || displays[0] || null
    readonly property var player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null
    readonly property color gold: Tint.accent
    readonly property int side: main.width < 718 ? 66 : 206
    property string backend: "/usr/bin/drift-control"
    function choose(key) {
        pageIndex = Math.max(0,sections.findIndex(s => s[0] === key))
        if (visible) update.restart()
    }
    function refresh() {
        if (!visible) return
        if (fetch.running || task.running) { update.restart(); return }
        fetch.section = page
        // Only read-only queries have a native implementation. Keep the
        // old backend for changes and as a fallback on older installations.
        const nativePage = ["devices","power","appearance"].includes(page)
        fetch.command = nativePage
            ? ["/bin/sh", "-c", '/usr/bin/drift-core state "$1" || exec /usr/bin/drift-control state "$1"', "drift", page]
            : [backend,"state",page]
        fetch.running = true
    }
    function act(...args) {
        if (task.running) return
        problem = ""
        task.command = [backend,...args.map(String)]
        task.running = true
    }
    function launch(...args) { visible=false; Quickshell.execDetached(args) }
    function changeScale(factor) { if (output) act("display",output.name,factor) }
    onPageChanged: {
        if (visible) {
            dataSet = ({}); problem=""; sleepPrompt=false
            main.forceActiveFocus()
            scroll.contentY=0
            update.restart()
        }
    }
    onOpened: { main.forceActiveFocus(); levels.refresh(); refresh() }
    onVisibleChanged: if (!visible) { dataSet=({}); sleepPrompt=false; problem="" }
    Timer {
        interval: 3500; repeat:true
        running:prefs.visible && ["sound","display","power"].includes(prefs.page)
        onTriggered: if (!fetch.running && !task.running) prefs.refresh()
    }
    Timer { id:update; interval:165; onTriggered:prefs.refresh() }
    Timer { interval:1000; repeat:true; running:prefs.visible && !!prefs.dataSet.confirm; onTriggered:prefs.refresh() }
    Process {
        id:fetch
        property string section
        stdout: StdioCollector {
            onStreamFinished: {
                if (prefs.visible && fetch.section === prefs.page && text.trim()) {
                    try {
                        prefs.dataSet=JSON.parse(text)
                        prefs.recording(!!prefs.dataSet.recording)
                    } catch(e) { prefs.problem="Could not read this device." }
                }
            }
        }
        onExited: code => { if (code && prefs.visible) prefs.problem="Device status unavailable. Try Refresh." }
    }
    Process {
        id:task
        onExited: code => {
            if (code) prefs.problem="That change is unavailable. Check your device and try again."
            if (!code && task.command[1]==="copy") prefs.visible=false
            update.restart()
        }
    }
    Timer {
        id:grab; interval:380
        property string action
        onTriggered: Quickshell.execDetached(["niri","msg","action",action])
    }
    component Heading: Text { font.family:Tint.face;
        textFormat: Text.PlainText; color:Tint.text; font.pixelSize:Tint.large?20:16; font.weight:Font.DemiBold
        width:parent.width; elide: Text.ElideRight
    }
    component Hint: Text { font.family:Tint.face;
        textFormat: Text.PlainText; color:Tint.secondary; width:parent.width
        wrapMode:Text.Wrap; font.pixelSize:Tint.large?18:14; lineHeight:1.15
    }
    component Tile: Rectangle {
        width:parent.width; height:contents.implicitHeight+32; radius:Tint.cardRadius
        color:Tint.panel; border.color:Tint.line
        default property alias internals:contents.data
        property Item content: Column { id:contents; parent:parentTile; x:17; y:16; width:parentTile.width-34; spacing:10 }
        id:parentTile
    }
    component Choices: Flow { width:parent.width; spacing:Tint.step }
    Item {
        id:main
        anchors.fill:parent
        focus:true
        Keys.onEscapePressed: prefs.visible=false
        Keys.onPressed: e => {
            if (e.key>=Qt.Key_1 && e.key<=Qt.Key_9) { prefs.pageIndex=e.key-Qt.Key_1; e.accepted=true }
            if (e.key===Qt.Key_Down || e.key===Qt.Key_Up) {
                prefs.pageIndex=(prefs.pageIndex+(e.key===Qt.Key_Down?1:prefs.sections.length-1))%prefs.sections.length
                e.accepted=true
            }
        }
        Rectangle {
            x:Tint.rtl ? parent.width-width : 0; width:prefs.side; anchors.top:parent.top; anchors.bottom:parent.bottom; radius:24
            color:Tint.rail
            Image { x:21; y:29; width:26; height:26; source:Tint.light ? "drift-day.svg" : "drift.svg" }
            Text { font.family:Tint.face; x:57; y:33; text:"DRIFT"; font.pixelSize:14; font.weight:Font.Bold; font.letterSpacing:3; color:prefs.gold; visible:prefs.side>100 }
            Column {
                y:76; width:parent.width-20; x:10; spacing:4
                Repeater {
                    model:prefs.sections
                    delegate:Rectangle {
                        required property int index
                        required property var modelData
                        width:parent.width; height:Math.min(46, (main.height-145)/prefs.sections.length); radius:Tint.buttonRadius
                        property bool picked:index===prefs.pageIndex
                        color:picked?prefs.gold:over.containsMouse?Tint.hover:"transparent"
                        Accessible.role:Accessible.Button; Accessible.name:modelData[1]; Accessible.onPressAction:prefs.pageIndex=index
                        Glyph { x:14; anchors.verticalCenter:parent.verticalCenter; text:parent.modelData[2]; font.pixelSize:18; color:parent.picked?Tint.contrast:Tint.secondary }
                        Text { font.family:Tint.face; x:46; anchors.verticalCenter:parent.verticalCenter; visible:prefs.side>100; text:parent.modelData[1]; font.pixelSize:15; font.weight:Font.Medium; color:parent.picked?Tint.contrast:Tint.text }
                        MouseArea { id:over; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor; onClicked:{prefs.pageIndex=parent.index; main.forceActiveFocus()} }
                    }
                }
            }
            Text { font.family:Tint.face; visible:prefs.side>100; x:24; anchors.bottom:parent.bottom; anchors.bottomMargin:20; color:Tint.secondary; text:"MyOS Drift    •    0.18"; font.pixelSize:13 }
        }
        Item {
            x:Tint.rtl?24:prefs.side+24; y:21; width:parent.width-prefs.side-48; height:parent.height-38
            Text { font.family:Tint.face; y:3; text:prefs.sections[prefs.pageIndex][1]; font.pixelSize:26; font.weight:Font.DemiBold; color:Tint.text }
            Chip { x:parent.width-83; icon:"\uf021"; Accessible.name:"Refresh"; onHit:{prefs.problem="";prefs.refresh()} }
            Chip { x:parent.width-36; icon:"\uf00d"; Accessible.name:"Close settings"; onHit:prefs.visible=false }
            Flickable {
                id:scroll; y:58;
                Connections {
                    target:main.Window.window
                    function onActiveFocusItemChanged() {
                        let item=main.Window.window?.activeFocusItem
                        let p=item
                        while (p && p!==body) p=p.parent
                        if (!p) return
                        let y=item.mapToItem(body,0,0).y
                        if (y<scroll.contentY || y+item.height>scroll.contentY+scroll.height)
                            scroll.contentY=Math.max(0,Math.min(y-12,scroll.contentHeight-scroll.height))
                    }
                } width:parent.width; height:parent.height-y
                contentWidth:width; contentHeight:body.implicitHeight+12; clip:true; boundsBehavior:Flickable.StopAtBounds
                Column {
                    id:body; width:scroll.width; spacing:Tint.gap
                    Hint { visible:!!prefs.problem; text:prefs.problem; color:Tint.danger }
                    Tile {
                        visible:!!prefs.dataSet.confirm; color:Tint.wash
                        Heading { text:"Keep this display change?" }
                        Hint { text:"Your previous layout returns in 15 seconds unless you keep this change." }
                        Choices {
                            Chip { filled:true; label:"Keep"; onHit:prefs.act("keep") }
                            Chip { label:"Undo"; onHit:prefs.act("undo") }
                        }
                    }
                    Column {
                        visible:prefs.page==="devices"; width:parent.width; spacing:Tint.gap
                        Rectangle {
                            width:parent.width; height:126; radius:Tint.cardRadius; color:Tint.sea
                            gradient:Gradient {
                                orientation:Gradient.Horizontal
                                GradientStop { position:0;color:Tint.sea }
                                GradientStop { position:1;color:Tint.tide }
                            }
                            Repeater {
                                model:5
                                Rectangle {
                                    required property int index
                                    x:parent.width-91-width/2; y:(parent.height-height)/2
                                    width:32+index*22; height:width; radius:width/2
                                    color:index===0?prefs.gold:"transparent"
                                    border.color:Qt.alpha(prefs.gold,0.42-index*0.075)
                                    border.width:2
                                }
                            }
                            Glyph { x:20; y:24; text:"\uf0ac"; color:prefs.gold; font.pixelSize:26 }
                            Text { font.family:Tint.face; x:21; y:56; text:prefs.controls.link; font.weight:Font.DemiBold; color:Tint.text; font.pixelSize:23 }
                            Text { font.family:Tint.face; x:21; y:89; text:"NetworkManager"; color:Tint.secondary; font.pixelSize:14 }
                        }
                        Tile {
                            Heading { text:"Wi-Fi and Ethernet" }
                            Hint { text:prefs.controls.wifi?"Choose a network or manage your saved connections.":"No Wi-Fi adapter detected. Wired connections are still available." }
                            Choices {
                                Chip { label:"Networks"; icon:"\uf1eb"; filled:true; onHit:prefs.quick("wifi") }
                                Chip { label:"Edit connections"; onHit:prefs.launch("nm-connection-editor") }
                            }
                        }
                        Tile {
                            Heading { text:"Bluetooth" }
                            Hint { text:prefs.controls.bt?.enabled ? "Pair headphones here, then choose them in Sound & media." : (prefs.controls.bt?.name || "No Bluetooth adapter detected.") }
                            Choices {
                                Chip { label:"Bluetooth devices"; icon:"\uf293"; onHit:prefs.quick("bt") }
                                Chip { label:"Pair a device"; enabled:!!prefs.controls.bt?.enabled; onHit:prefs.launch("blueman-manager") }
                            }
                        }
                        Tile {
                            Heading { text:"System tray" }
                            Hint { text:"Press Tab to reach an app, then Enter to open its menu." }
                            Choices {
                                Repeater {
                                    model:SystemTray.items
                                    delegate:Chip {
                                        required property var modelData
                                        label:(modelData.title || modelData.id || "Tray item").slice(0,32)
                                        onHit:{
                                            if (modelData.hasMenu) {
                                                const p=mapToItem(prefs.contentItem,0,height)
                                                modelData.display(prefs,p.x,p.y)
                                            } else {
                                                modelData.activate()
                                                prefs.visible=false
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                    Column {
                        visible:prefs.page==="sound"; width:parent.width; spacing:Tint.gap
                        Tile {
                            Heading { text:"Output   ·   "+(prefs.levels.volume<0?"Unavailable":prefs.levels.muted?"Muted":prefs.levels.volume+"%") }
                            Choices {
                                Chip { icon:"\uf027"; label:"−5%"; enabled:!!prefs.levels.audio; onHit:prefs.levels.setVolume(prefs.levels.volume-5) }
                                Chip { icon:"\uf028"; label:"+5%"; enabled:!!prefs.levels.audio; onHit:prefs.levels.setVolume(prefs.levels.volume+5) }
                                Chip { label:prefs.levels.muted?"Unmute":"Mute"; enabled:!!prefs.levels.audio; onHit:prefs.levels.mute() }
                                Chip { label:"Mixer"; onHit:prefs.launch("pavucontrol") }
                            }
                            Repeater {
                                model:prefs.dataSet.outputsAudio || []
                                delegate:Chip {
                                    required property var modelData
                                    icon:modelData.current?"\uf00c":"\uf025"
                                    filled:modelData.current
                                    width:parent.width
                                    label:modelData.label.length > 39 ? modelData.label.slice(0,37)+"…" : modelData.label
                                    onHit:prefs.act("speaker",modelData.name)
                                }
                            }
                            Hint { text:prefs.dataSet.mic?"Input   ·   "+prefs.dataSet.mic:"No microphone source reported." }
                            Chip { visible:!!prefs.dataSet.mic; label:(prefs.dataSet.mic||"").includes("MUTED")?"Unmute microphone":"Mute microphone"; onHit:prefs.act("mic") }
                        }
                        Tile {
                            Heading { text:prefs.player?.trackTitle || prefs.player?.identity || "Now playing" }
                            Hint { text:prefs.player ? (prefs.player.trackArtist || prefs.player.identity) + (prefs.player.isPlaying?"   •   Playing":"   •   Paused") : "Start music or video in a compatible app to use these controls." }
                            Choices {
                                Chip { icon:"\uf048"; label:"Previous"; enabled:!!prefs.player?.canGoPrevious; onHit:prefs.player.previous() }
                                Chip { icon:prefs.player?.isPlaying?"\uf04c":"\uf04b"; label:prefs.player?.isPlaying?"Pause":"Play"; filled:true; enabled:!!prefs.player?.canTogglePlaying; onHit:prefs.player.togglePlaying() }
                                Chip { icon:"\uf051"; label:"Next"; enabled:!!prefs.player?.canGoNext; onHit:prefs.player.next() }
                            }
                        }
                    }
                    Tile {
                        visible:prefs.page==="display" || prefs.page==="capture"
                        Heading { text:prefs.page==="capture"?"Screen to record":"Connected screens" }
                        Choices {
                            Repeater {
                                model:prefs.displays
                                delegate:Chip {
                                    required property var modelData
                                    filled:prefs.output?.name===modelData.name
                                    label:(modelData.name==="winit"?"Software display":modelData.name.slice(0,22))+"    "+modelData.width+" × "+modelData.height
                                    icon:"\uf108"; onHit:prefs.target=modelData.name
                                }
                            }
                        }
                        Hint { visible:prefs.page==="display";text:prefs.displays.length>1?"Select a display to change its size or position.":"One screen detected. Try Automatic graphics at boot for separate physical displays." }
                    }
                    Column {
                        width:parent.width; spacing:Tint.gap; visible:prefs.page==="display"
                        Tile {
                            Heading { text:"Scale   ·   "+Math.round((prefs.output?.scale||1)*100)+"%" }
                            Choices {
                                Repeater {
                                    model:[1,1.25,1.5,1.75,2]
                                    delegate:Chip {
                                        required property real modelData
                                        label:Math.round(modelData*100)+"%"
                                        filled:Math.abs((prefs.output?.scale||1)-modelData)<0.01
                                        enabled:!!prefs.output && !prefs.dataSet.confirm && prefs.output.width*prefs.output.scale/modelData>=640 && prefs.output.height*prefs.output.scale/modelData>=440
                                        onHit:prefs.changeScale(modelData)
                                    }
                                }
                            }
                            Hint { text:"Larger scales make text and controls bigger. Sizes that leave too little room are disabled." }
                        }
                        Tile {
                            visible:prefs.displays.length>1
                            Heading { text:"Place this screen" }
                            Choices {
                                Repeater {
                                    model:["Left","Right","Above","Below","Auto"]
                                    delegate:Chip { required property string modelData; label:modelData; enabled:!prefs.dataSet.confirm; onHit:prefs.act("display",prefs.output.name,modelData.toLowerCase()) }
                                }
                            }
                        }
                        Tile {
                            Heading { text:prefs.levels.light<0?"Use your monitor controls":"Brightness   ·   "+prefs.levels.light+"%" }
                            Choices {
                                visible:prefs.levels.light>=0
                                Chip { label:"Dim"; onHit:prefs.levels.setLight(prefs.levels.light-5) }
                                Chip { label:"Brighten"; onHit:prefs.levels.setLight(prefs.levels.light+5) }
                            }
                        }
                    }
                    Column {
                        width:parent.width; spacing:Tint.gap; visible:prefs.page==="appearance"
                        Rectangle {
                            width:parent.width; height:115; radius:Tint.cardRadius; color:Tint.field
                            Image { anchors.fill:parent; anchors.margins:7; fillMode:Image.PreserveAspectCrop; source:"file:///usr/share/sddm/themes/myos-drift/wall.jpg" }
                            Rectangle { anchors.fill:parent; color:Tint.shade }
                            Glass {
                                width:216; height:52; x:22; y:21
                                Chip { x:8; y:8; label:"Home"; filled:true }
                                Text { font.family:Tint.face; x:105; y:16; color:Tint.text; text:"Studio" }
                            }
                        }
                        Tile {
                            Heading { text:"Accent  ·  Matugen" }
                            Choices {
                                Repeater {
                                    model:["Wallpaper","Tide","Iris","Rose"]
                                    delegate: Chip {
                                        required property var modelData
                                        label:modelData; icon:"\uf111"
                                        tone:Tint.tone(modelData); filled:Tint.choice===modelData
                                        ink:filled?Tint.contrast:tone
                                        onHit:prefs.act("accent",modelData)
                                    }
                                }
                            }
                            Chip { label:Tint.dim?"Restore wallpaper":"Dim wallpaper"; onHit:prefs.act("dim") }
                        }
                        Tile {
                            Heading { text:"Desktop and apps" }
                            Choices {
                                Chip { label:"Light"; icon:"\uf185"; filled:Tint.light; onHit:prefs.act("appearance","prefer-light") }
                                Chip { label:"Dark"; icon:"\uf186"; filled:!Tint.light; onHit:prefs.act("appearance","prefer-dark") }
                            }
                            Hint { text:"Super + Shift + D switches light and dark. Some apps need to reopen." }
                        }
                    }
                    Column {
                        visible:prefs.page==="keyboard"; width:parent.width; spacing:Tint.gap
                        Tile {
                            Heading { text:"Access & languages" }
                            Chip { label:"Open access settings   ·   Super + U"; onHit:prefs.launch("drift-access") }
                            Hint { text:"Super + Alt + S toggles the Orca screen reader." }
                        }
                        Tile {
                            Heading { text:"Input layout" }
                            Repeater {
                                model:prefs.dataSet.names || []
                                delegate: Chip {
                                    required property int index
                                    required property string modelData
                                    width:parent.width; label:modelData
                                    filled:prefs.dataSet.current_idx===index
                                    icon:filled?"\uf00c":"\uf11c"; onHit:prefs.act("keyboard",index)
                                }
                            }
                        }
                        Tile {
                            Heading { text:"Super + Shift + Space" }
                            Hint { text:"Cycle through layouts. Locking returns to US English for your Drift password." }
                            Hint { text:"Super + I for Settings    •    Super + A for quick controls\nSuper + V for Clipboard    •    Super + Space for Apps" }
                        }
                    }
                    Column {
                        visible:prefs.page==="power"; width:parent.width; spacing:Tint.gap
                        Tile {
                            Heading { text:"Power   ·   "+prefs.power }
                            Hint { text:!prefs.dataSet.profiles?"Checking power settings…":prefs.dataSet.profile?"Current profile   ·   "+prefs.dataSet.profile:"No adjustable power profile reported." }
                            Choices {
                                Repeater {
                                    model:prefs.dataSet.profiles || []
                                    delegate: Chip {
                                        required property string modelData
                                        filled:prefs.dataSet.profile===modelData
                                        label:({"power-saver":"Save power","balanced":"Balanced","performance":"Performance"})[modelData]
                                        onHit:prefs.act("profile",modelData)
                                    }
                                }
                            }
                        }
                        Tile {
                            Heading { text:"Sleep and privacy" }
                            Hint { text:prefs.dataSet.suspend===undefined?"Checking sleep support…":!prefs.dataSet.suspend?"For sleep, boot RAM login with 6 GiB or more.":prefs.protectedLogin?"Your screen locks before sleep. Keep the live USB connected.":"This password-free session wakes unlocked. Keep the live USB connected." }
                            Choices {
                                Chip { label:prefs.sleepPrompt?"Confirm sleep":"Suspend"; enabled:!!prefs.dataSet.suspend; filled:prefs.sleepPrompt; onHit:{
                                    if (!prefs.sleepPrompt) prefs.sleepPrompt=true
                                    else { prefs.sleepPrompt=false; prefs.act("sleep"); prefs.visible=false }
                                } }
                                Chip { label:"Cancel"; visible:prefs.sleepPrompt; onHit:prefs.sleepPrompt=false }
                                Chip { label:"Lock now"; enabled:prefs.protectedLogin; icon:"\uf023"; onHit:prefs.launch("drift-lock") }
                            }
                            Hint { text:prefs.protectedLogin?"Locks automatically after 5 minutes idle.":"Boot with Graphical login to enable screen lock." }
                        }
                        Chip { label:"Power menu"; icon:"\uf011"; onHit:{prefs.visible=false; prefs.controls.session("power")} }
                    }
                    Column {
                        visible:prefs.page==="capture"; width:parent.width; spacing:Tint.gap
                        Tile {
                            Heading { text:prefs.dataSet.recording?"Recording screen":"Screen recording" }
                            Hint { text:"Video only. Saves to Videos. Stops at 10 minutes, about 256 MiB or low space. Super + Shift + R starts or stops." }
                            Choices {
                                Chip {
                                    label:prefs.dataSet.recording?"Stop recording":"Start recording"; filled:true; icon:"\uf111"
                                    enabled:!!prefs.dataSet.recording || !!prefs.output
                                    tone:prefs.dataSet.recording?Tint.danger:prefs.gold
                                    onHit:{ prefs.act("record",prefs.output?.name || ""); prefs.visible=false }
                                }
                                Chip { label:"Open Videos"; onHit:prefs.launch("thunar",Quickshell.env("HOME")+"/Videos") }
                            }
                        }
                        Tile {
                            Heading { text:"Screenshot" }
                            Choices {
                                Chip { label:"Select area"; onHit:{prefs.visible=false;grab.action="screenshot";grab.restart()} }
                                Chip { label:"Full screen"; onHit:{prefs.visible=false;grab.action="screenshot-screen";grab.restart()} }
                                Chip { label:"Open Pictures"; onHit:prefs.launch("thunar",Quickshell.env("HOME")+"/Pictures") }
                            }
                            Hint { text:"Start screen sharing in your browser. A separate prompt asks you what to share." }
                        }
                    }
                    Column {
                        visible:prefs.page==="defaults"; width:parent.width; spacing:Tint.gap
                        Tile {
                            Heading { text:"Open files with" }
                            Hint { text:"Choose an app for each file type. Your changes last until you shut down this live session." }
                            Repeater {
                                model:prefs.dataSet.handlers || []
                                delegate:Column {
                                    id:category
                                    required property var modelData
                                    required property int index
                                    property bool expanded:false
                                    readonly property var icons:["\uf07b","\uf15c","\uf1c1","\uf03e","\uf03e","\uf0ac","\uf001","\uf03d","\uf187","\uf1c2","\uf1c3","\uf1c4","\uf0ce"]
                                    width:parent.width; spacing:6
                                    Rectangle { width:parent.width;height:1;color:Tint.line }
                                    Item {
                                        width:parent.width; height:39
                                        Glyph { x:3; anchors.verticalCenter:parent.verticalCenter; text:category.icons[category.index] || "\uf15b"; color:Tint.accent; font.pixelSize:18 }
                                        Text { x:35; anchors.verticalCenter:parent.verticalCenter; text:category.modelData.title; font.family:Tint.face; font.pixelSize:15; color:Tint.text; font.weight:Font.DemiBold }
                                        Chip {
                                            anchors.verticalCenter:parent.verticalCenter; anchors.right:parent.right
                                            label:category.modelData.name.slice(0,22)
                                            icon:category.modelData.choices.length>1?(category.expanded?"\uf106":"\uf107"):"\uf00c"
                                            Accessible.name:category.modelData.title+" · "+category.modelData.name
                                            onHit:category.expanded=!category.expanded
                                        }
                                    }
                                    Hint { visible:category.expanded; text:category.modelData.mime+(category.modelData.choices.length===1?"   ·   One compatible app installed":"") }
                                    Choices {
                                        visible:category.expanded && category.modelData.choices.length>1
                                        Repeater {
                                            model:category.modelData.choices
                                            delegate:Chip {
                                                required property var modelData
                                                filled:modelData.key===category.modelData.active
                                                label:modelData.name.slice(0,25)
                                                onHit:prefs.act("handler",category.modelData.mime,modelData.key)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        Tile {
                            Heading { text:"More tools" }
                            Choices {
                                Chip { label:"Terminal"; icon:"\uf120"; onHit:prefs.launch("foot") }
                                Chip { label:"Monitor"; icon:"\uf080"; onHit:prefs.launch("xfce4-taskmanager") }
                                Chip { label:"Software"; icon:"\uf290"; onHit:prefs.launch("drift-store") }
                            }
                        }
                    }
                    Column {
                        visible:prefs.page==="clipboard"; width:parent.width; spacing:Tint.gap
                        Tile {
                            Heading { text:prefs.dataSet.saving?"Text history is on":"Text history is off" }
                            Hint { text:"Keeps up to 20 short text items in memory, including the current clipboard. Apps may copy passwords without marking them private. Turn off history before copying secrets." }
                            Choices {
                                Chip { label:prefs.dataSet.saving?"Turn off and erase":"Enable for this session"; filled:true; onHit:prefs.act(prefs.dataSet.saving?"forget":"remember") }
                                Chip { label:"Clear history"; enabled:!!prefs.dataSet.clips?.length; onHit:prefs.act("clear") }
                            }
                        }
                        Hint { text:"Select an item to copy it again. Locking or logging out erases the history."; visible:!!prefs.dataSet.saving }
                        Repeater {
                            model:prefs.dataSet.clips || []
                            delegate:Chip { required property var modelData; label:modelData.text.slice(0,Math.floor((width-62)/14)); icon:"\uf0c5"; width:parent.width; clip:true; onHit:prefs.act("copy",modelData.key) }
                        }
                    }
                }
            }
            Rectangle {
                anchors.right:parent.right; anchors.rightMargin:-11; width:4; radius:2; color:Tint.line
                y:scroll.y+scroll.visibleArea.yPosition*scroll.height
                height:scroll.visibleArea.heightRatio*scroll.height; visible:scroll.contentHeight>scroll.height
            }
        }
    }
}
