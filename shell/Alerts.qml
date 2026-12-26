import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications

Scope {
    id: alerts
    required property string link
    // Keep the historical event, but clear the transient notice after reconnection.
    onLinkChanged: if (link !== "Checking" && link !== "Offline" &&
        recent?.name === "NetworkManager Applet" && recent.title === "Disconnected") recent = null
    property var log: []
    property bool quiet: false
    readonly property int unread: log.filter(item => item.unread).length
    property var recent: null
    property alias visible: inbox.visible
    function received(n) {
        n.tracked = true
        const data = {key:n.id, unread:!inbox.visible, urgent:n.urgency === NotificationUrgency.Critical, name:n.appName.slice(0,90) || "Notification", title:n.summary.slice(0,250),
                      body:n.body.slice(0,1200), time:Qt.formatTime(new Date(),"hh:mm")}
        let keep = log.filter(item => item.key !== n.id)
        if (!n.transient) {
            keep.unshift(data)
        }
        while (keep.length > 50) dismiss(keep.pop().key)
        log = keep
        if ((!quiet || n.urgency === NotificationUrgency.Critical) && !inbox.visible) {
            recent = data
            toastTime.interval = n.expireTimeout > 0 ? Math.min(8500,n.expireTimeout) : 5400
            toastTime.restart()
        }
    }
    function active(key) { return server.trackedNotifications.values.find(n => n.id === key) }
    function dismiss(key) {
        const n = active(key)
        if (n) n.dismiss()
        if (recent && recent.key === key) recent = null
    }
    function clearAll() {
        recent=null; log=[]
        for (const n of server.trackedNotifications.values.slice()) n.dismiss()
    }
    function silence() { quiet = !quiet; if (quiet && !recent?.urgent) recent=null }
    NotificationServer {
        id: server
        bodySupported: true
        actionsSupported: true
        persistenceSupported: true
        onNotification: n => alerts.received(n)
    }
    Variants {
        model: server.trackedNotifications.values
        delegate: Timer {
            required property var modelData
            interval: modelData.expireTimeout > 0 ? modelData.expireTimeout : 7000
            running: modelData.expireTimeout !== 0 && modelData.urgency !== NotificationUrgency.Critical
            onTriggered: if (modelData) modelData.expire()
        }
    }
    Timer { id: toastTime; onTriggered: alerts.recent = null }
    PanelWindow {
        visible: alerts.recent !== null
        WlrLayershell.namespace: "drift-notification"
        WlrLayershell.layer: WlrLayer.Overlay
        anchors { right: true; top: true }
        margins { top: 67; right: 16 }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"; implicitWidth: 382; implicitHeight: alerts.recent?.body ? 120 : 86
        Glass {
            anchors.fill: parent; radius: 21
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: inbox.visible = true }
            Rectangle { x:9; y:21; width:3; radius:2; height:parent.height-42; color:alerts.recent?.urgent?Tint.danger:Tint.accent }
            Text { font.family:Tint.face; x:25; y:15; width:234; text:alerts.recent?.name || ""; font.pixelSize:13; color:alerts.recent?.urgent?Tint.danger:Tint.accent; textFormat:Text.PlainText; elide:Text.ElideRight }
            Text { font.family:Tint.face; x:278; y:15; text:alerts.recent?.time || ""; font.pixelSize:13; color:Tint.secondary }
            Text { font.family:Tint.face; x:25; y:41; width:332; text:alerts.recent?.title || ""; font.pixelSize:16; font.weight:Font.DemiBold; color:Tint.text; textFormat:Text.PlainText; elide:Text.ElideRight }
            Text { font.family:Tint.face; x:25; y:68; width:332; text:alerts.recent?.body || ""; font.pixelSize:14; color:Tint.secondary; textFormat:Text.PlainText; wrapMode:Text.Wrap; maximumLineCount:2; elide:Text.ElideRight }
            Chip { Accessible.name:"Hide notification"; x:334; y:9; height:30; icon:"\uf00d"; onHit:alerts.recent=null }
        }
    }
    Sheet {
        id: inbox
        boxWidth:416; boxHeight:534
        Shortcut { sequence:"Ctrl+D"; enabled:inbox.visible; onActivated:alerts.silence() }
        Shortcut { sequence:"Ctrl+Delete"; enabled:inbox.visible; onActivated:alerts.clearAll() }
        WlrLayershell.namespace: "drift-history"
        onOpened: { alerts.log=alerts.log.map(item=>Object.assign({},item,{unread:false})); alerts.recent=null }
        Text { font.family:Tint.face; x:23; y:21; text:"Notifications"; font.pixelSize:23; font.weight:Font.DemiBold; color:Tint.text }
        Chip { x:parent.width-width-18; y:18; label:"Clear all"; enabled:alerts.log.length>0; onHit:alerts.clearAll() }
        Chip { x:20; y:65; width:parent.width-40; filled:alerts.quiet; icon:"\uf186"; label:alerts.quiet?"Do not disturb   ·   On":"Do not disturb   ·   Off"; onHit:alerts.silence() }
        Text { font.family:Tint.face; anchors.centerIn: parent; visible:!alerts.log.length; text:"You're all caught up"; color:Tint.secondary; font.pixelSize:16 }
        ListView {
            x:18; y:117; width:parent.width-36; height:parent.height-y-18
            clip:true; spacing:9; model:alerts.log
            delegate: Rectangle {
                id: note
                required property var modelData
                property var live: alerts.active(modelData.key)
                width:ListView.view.width; color:Tint.panel; border.color:note.modelData.urgent?Tint.danger:Tint.line; radius:Tint.cardRadius; height:message.height+32
                Column {
                    id:message; x:16; y:14; width:parent.width-32; spacing:5
                    Text { font.family:Tint.face; text:(note.modelData.urgent?"Urgent   ·   ":"")+note.modelData.name+"   ·   "+note.modelData.time; width:parent.width-37; elide:Text.ElideRight; font.pixelSize:12; color:note.modelData.urgent?Tint.danger:Tint.accent; textFormat:Text.PlainText }
                    Text { font.family:Tint.face; text:note.modelData.title; font.pixelSize:16; font.weight:Font.DemiBold; color:Tint.text; width:parent.width; wrapMode:Text.Wrap; textFormat:Text.PlainText }
                    Text { font.family:Tint.face; visible:!!text; text:note.modelData.body; color:Tint.secondary; font.pixelSize:14; width:parent.width; wrapMode:Text.Wrap; textFormat:Text.PlainText }
                    Flow {
                        width:parent.width; spacing:6
                        Repeater {
                            model:note.live?.actions || []
                            delegate: Chip { required property var modelData; label:(modelData.text || "Open").slice(0,26); onHit:modelData.invoke() }
                        }
                    }
                }
                Chip { Accessible.name:"Dismiss "+note.modelData.title; x:parent.width-42; y:8; height:27; icon:"\uf00d"; onHit: { const k=note.modelData.key; alerts.dismiss(k); alerts.log=alerts.log.filter(v=>v.key!==k) } }
            }
        }
    }
}
