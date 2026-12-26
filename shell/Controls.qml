import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Networking
import Quickshell.Bluetooth

Sheet {
    id: center
    WlrLayershell.namespace:"drift-settings"
    required property var levels
    required property string link
    required property string power
    required property bool protectedLogin
    signal allSettings()
    signal session(string action)
    property var wifi: Networking.devices.values.find(d=>d.type === DeviceType.Wifi) ?? null
    property var bt: Bluetooth.defaultAdapter
    property var selected: null
    property string page: "main"
    property string error: ""
    required property var notifications
    Shortcut { sequence:"Ctrl+D"; enabled:center.visible && center.page==="main"; onActivated:center.notifications.silence() }
    boxWidth: 416
    boxHeight: 534
    onWifiChanged: {
        if (wifi) wifi.scannerEnabled=visible && page==="wifi"
        selected=null; password.clear(); error=""
    }
    onOpened: levels.refresh()
    onVisibleChanged: {
        levels.silent=visible
        if (!visible) { page="main"; selected=null; password.clear(); error="" }
    }
    onPageChanged: {
        if (wifi) wifi.scannerEnabled=page==="wifi"
        if (page!=="wifi") { selected=null; password.clear(); error="" }
    }
    function app(cmd) { visible=false; Quickshell.execDetached(cmd) }
    function connectTo(n) {
        if (!n || n.stateChanging) return
        password.clear(); error=""; selected=n
        if (n.connected) n.disconnect()
        else if (n.known || n.security===WifiSecurityType.Open || n.security===WifiSecurityType.Owe) n.connect()
        else if ([WifiSecurityType.Wpa2Psk,WifiSecurityType.WpaPsk,WifiSecurityType.Sae].includes(n.security)) password.forceActiveFocus()
        else { selected=null; app(["nm-connection-editor"]) }
    }
    function join() {
        if (selected && !selected.stateChanging && password.text) { selected.connectWithPsk(password.text); password.clear() }
    }
    Connections {
        target: center.selected
        function onConnectionFailed(reason) { center.error="Could not join. Check the password or open Network Setup." }
    }
    component Label: Text { font.family:Tint.face; textFormat:Text.PlainText; color:Tint.text; font.pixelSize:14; elide:Text.ElideRight }
    component DeviceTile: Rectangle {
        property string symbol
        property string title
        property string stateText
        property bool active
        property bool available
        signal turn()
        signal details()
        activeFocusOnTab:true
        Accessible.role:Accessible.Button
        Accessible.name:title+" "+stateText
        Accessible.onPressAction:details()
        Keys.onReturnPressed:details()
        Keys.onSpacePressed: if (available) turn()
        border.width:activeFocus?3:0
        border.color:ink
        radius:Tint.cardRadius; height:85
        color:active?Tint.accent:Tint.panel
        Behavior on color { ColorAnimation { duration:Tint.motion } }
        property color ink: active?Tint.contrast:Tint.text
        Glyph { x:15; y:12; text:parent.symbol; color:parent.ink; font.pixelSize:23 }
        Label { x:15; y:42; text:parent.title; font.weight:Font.DemiBold; color:parent.ink }
        Label { x:15; y:60; width:parent.width-32; text:parent.stateText; font.pixelSize:12; opacity:0.78; color:parent.ink }
        MouseArea { anchors.fill:parent; cursorShape:Qt.PointingHandCursor; onClicked:parent.details() }
        Rectangle {
            x:parent.width-53; y:11; width:40; height:23; radius:12; color:parent.active?"#bc172c3b":Tint.chip
            visible:parent.available
            Rectangle { x:parent.parent.active?20:3; y:3; width:17; height:17; radius:9; color:"white" }
            MouseArea { anchors.fill:parent; anchors.margins:-5; cursorShape:Qt.PointingHandCursor; onClicked:parent.parent.turn() }
        }
    }
    component Meter: Rectangle {
        property string title
        property string symbol
        property int value
        property string subtitle
        signal change(int v)
        signal shortcut()
        height:68; radius:Tint.cardRadius; color:Tint.panel; width:parent.width
        Chip { Accessible.name:parent.title; enabled:parent.value>=0; x:11; y:13; height:42; width:43; icon:parent.symbol; onHit:parent.shortcut() }
        Label { x:67; y:12; width:parent.width-131; text:parent.title; font.weight:Font.DemiBold }
        Label { anchors.right:parent.right; anchors.rightMargin:16; y:12; text:parent.value>=0 ? parent.value+"%" : ""; color:Tint.accent }
        Label { x:67; y:36; visible:parent.value<0; text:parent.subtitle; font.pixelSize:12; color:Tint.secondary }
        Rectangle {
            id: track
            activeFocusOnTab:true
            Accessible.role:Accessible.Slider
            Accessible.name:parent.title+' '+parent.value+'%'
            Keys.onLeftPressed:parent.change(Math.max(0,parent.value-5))
            Keys.onRightPressed:parent.change(Math.min(100,parent.value+5))
            border.width:activeFocus?2:0; border.color:Tint.text
            x:67; y:43; width:parent.width-86; height:6; radius:3; color:Tint.line; visible:parent.value>=0
            Rectangle { width:parent.width*Math.min(100,Math.max(0,parent.parent.value))/100; height:6; radius:3; color:Tint.accent
                Rectangle { x:parent.width-6; y:-4; width:14; height:14; radius:7; color:Tint.text }
            }
            MouseArea {
                anchors.fill:parent; anchors.topMargin:-11; anchors.bottomMargin:-11
                cursorShape:Qt.PointingHandCursor
                onPressed: track.parent.change(Math.min(100,Math.max(0,Math.round(100*mouseX/width))))
                onPositionChanged: if (pressed) track.parent.change(Math.min(100,Math.max(0,Math.round(100*mouseX/width))))
            }
        }
    }
    Label { x:22; y:22; text: center.page==="main"?"Quick settings":center.page==="wifi"?"Network":"Bluetooth"; font.pixelSize:23; font.weight:Font.DemiBold }
    Chip { Accessible.name:center.page==="main"?"Close controls":"Back"; x:parent.width-57; y:18; icon:center.page==="main"?"\uf00d":"\uf060"; onHit:if (center.page==="main") center.visible=false; else center.page="main" }
    Flickable {
        visible:center.page==="main"
        x:18; y:70; width:parent.width-36; height:parent.height-y-14; clip:true; contentHeight:stack.height
        Column {
            id:stack; width:parent.width; spacing:9
            Row {
                width:parent.width; spacing:10
                DeviceTile {
                    width:(parent.width-10)/2; title:center.wifi?"Wi-Fi":"Network"; symbol:center.wifi?"\uf1eb":"\uf0ac"
                    available:!!center.wifi && Networking.wifiHardwareEnabled
                    active:available && Networking.wifiEnabled
                    stateText:!center.wifi?center.link:!available?"Hardware blocked":active?(center.wifi.networks.values.find(n=>n.connected)?.name || "On"):"Off"
                    onTurn: Networking.wifiEnabled=!Networking.wifiEnabled
                    onDetails:center.page="wifi"
                }
                DeviceTile {
                    width:(parent.width-10)/2; title:"Bluetooth"; symbol:"\uf293"
                    available:!!center.bt; active:available && center.bt.enabled
                    stateText:!available?"No adapter":active?(center.bt.devices.values.find(d=>d.connected)?.name || "On"):"Off"
                    onTurn:center.bt.enabled=!center.bt.enabled
                    onDetails:center.page="bt"
                }
            }
            Row {
                width:parent.width; spacing:10
                Chip { width:(parent.width-10)/2; height:41; size:14; icon:"\uf186"; label:center.notifications.quiet?"Quiet mode on":"Do not disturb"; filled:center.notifications.quiet; onHit:center.notifications.silence() }
                Chip { width:(parent.width-10)/2; height:41; size:14; icon:"\uf042"; label:Tint.light?"Use dark mode":"Use light mode"; onHit:center.app(["drift-theme","mode","toggle"]) }
            }
            Meter {
                title:levels.muted?"Muted":"Volume"; symbol:levels.muted?"\uf026":"\uf028"; value:levels.volume; subtitle:"No sound output"
                onChange:v=>levels.setVolume(v)
                onShortcut:levels.mute()
            }
            Meter {
                title:"Brightness"; symbol:"\uf185"; value:levels.light; subtitle:"Use your monitor controls"
                onChange:v=>levels.setLight(v)
                onShortcut:levels.refresh()
            }
            Row {
                width:parent.width; spacing:Tint.step
                Chip { width:(parent.width-8)/2; label:"Sound"; icon:"\uf1de"; onHit:center.app(["pavucontrol"]) }
                Chip { width:(parent.width-8)/2; label:"Network"; icon:"\uf0ac"; onHit:center.page="wifi" }
            }
            Row {
                width:parent.width; spacing:Tint.step
                Chip { width:(parent.width-8)/2; label:"Screenshot"; icon:"\uf030"; onHit: { center.visible=false; capture.restart() } }
                Chip { width:(parent.width-8)/2; label:"All settings"; icon:"\uf013"; onHit:center.allSettings() }
            }
            Rectangle { width:parent.width; height:1; color:Tint.line }
            Row {
                width:parent.width; spacing:Tint.step
                Label { width:parent.width-151; height:36; verticalAlignment:Text.AlignVCenter; text:"  "+center.power+"  ·  "+(center.protectedLogin?"Signed in":"Live USB"); color:Tint.secondary }
                Chip { icon:"\uf023"; Accessible.name:"Lock"; enabled:center.protectedLogin; onHit:center.session("lock") }
                Chip { icon:"\uf08b"; Accessible.name:"Log out"; onHit:center.session("logout") }
                Chip { icon:"\uf011"; Accessible.name:"Power"; filled:true; onHit:center.session("power") }
            }
        }
    }
    Timer { id:capture; interval:230; onTriggered:Quickshell.execDetached(["niri","msg","action","screenshot"]) }
    Column {
        visible:center.page==="bt"; x:20; y:83; width:parent.width-40; spacing:16
        Label { text:center.bt?.name || "No Bluetooth adapter detected"; width:parent.width; font.pixelSize:16 }
        Chip { label:center.bt?.enabled?"Turn Bluetooth off":"Turn Bluetooth on"; enabled:!!center.bt; onHit:center.bt.enabled=!center.bt.enabled }
        Chip { label:"Pair and manage devices"; icon:"\uf293"; enabled:!!center.bt?.enabled; onHit:center.app(["blueman-manager"]) }
        ListView {
            width:parent.width; height:235; clip:true; spacing:6
            model:center.bt?.devices.values.filter(d=>d.paired) ?? []
            delegate: Chip { required property var modelData; label:(modelData.connected?"Disconnect   ":"Connect   ")+modelData.name.slice(0,23); onHit: modelData.connected ? modelData.disconnect() : modelData.connect() }
        }
    }
    Item {
        visible:center.page==="wifi"; x:20; y:74; width:parent.width-40; height:parent.height-88
        Label { text:"Connection    ·    "+center.link; font.pixelSize:15; width:parent.width-130 }
        Chip { x:parent.width-width; y:-6; label:Networking.wifiEnabled?"Wi-Fi off":"Wi-Fi on"; enabled:!!center.wifi && Networking.wifiHardwareEnabled; onHit:Networking.wifiEnabled=!Networking.wifiEnabled }
        Row {
            y:46; spacing:Tint.step; width:parent.width
            Chip { width:(parent.width-8)/2; label:"Edit connections"; onHit:center.app(["nm-connection-editor"]) }
            Chip { width:(parent.width-8)/2; label:"Network Setup"; onHit:center.app(["foot","nmtui"]) }
        }
        Label { y:108; text:!center.wifi?"No Wi-Fi adapter detected":Networking.wifiEnabled?"Nearby networks":"Wi-Fi is turned off"; color:Tint.secondary; font.pixelSize:14 }
        ListView {
            y:140; width:parent.width; height:Math.max(45,parent.height-236); clip:true; spacing:5
            model:center.page==="wifi" && Networking.wifiEnabled ? (center.wifi?.networks.values ?? []) : []
            delegate: Rectangle {
                required property var modelData
                activeFocusOnTab:true
                Accessible.role:Accessible.Button
                Accessible.name:modelData.name+(modelData.connected?" disconnect":" join")
                Accessible.onPressAction:center.connectTo(modelData)
                Keys.onReturnPressed:center.connectTo(modelData)
                Keys.onSpacePressed:center.connectTo(modelData)
                border.color:Tint.accent; border.width:activeFocus?2:0
                onActiveFocusChanged:if (activeFocus) ListView.view.currentIndex=index
                required property int index
                height:44; width:ListView.view.width; radius:12; color:hover.containsMouse?Tint.hover:Tint.panel
                Label { x:13; y:13; text:parent.modelData.name; width:parent.width-113 }
                Label { x:parent.width-94; y:13; color:Tint.accent; text:parent.modelData.stateChanging?"Working…":parent.modelData.connected?"Disconnect":"Join" }
                MouseArea { id:hover; anchors.fill:parent; cursorShape:Qt.PointingHandCursor; hoverEnabled:true; onClicked:center.connectTo(parent.modelData) }
            }
        }
        Label { y:parent.height-85; width:parent.width; wrapMode:Text.Wrap; color:Tint.accent; text:center.error || (center.selected?.name ?? "") }
        Row {
            y:parent.height-49; width:parent.width; spacing:10
            visible:!!center.selected && !center.selected.known && !center.selected.connected && ![WifiSecurityType.Open,WifiSecurityType.Owe].includes(center.selected.security)
            Rectangle { width:parent.width-95; height:40; radius:12; color:Tint.field
                TextInput {
                    id:password; Accessible.name:"Wi-Fi password"; activeFocusOnTab:true; anchors.fill:parent; anchors.margins:10; color:Tint.text; echoMode:TextInput.Password; clip:true
                    onAccepted:center.join()
                    Label { visible:!password.text; text:"Wi-Fi password"; color:Tint.secondary }
                }
            }
            Chip { label:"Join"; enabled:!!password.text && !center.selected?.stateChanging; filled:true; onHit:center.join() }
        }
    }
}
