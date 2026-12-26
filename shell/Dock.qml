import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: dock
    WlrLayershell.namespace:"drift-dock"
    required property var windows
    readonly property var cfg: Tint.layout
    readonly property bool vertical: cfg.side==="Left" || cfg.side==="Right"
    readonly property bool startEdge: vertical ? cfg.side==="Left" : !!cfg.swap
    readonly property bool labels: cfg.labels===true
    readonly property int iconSize: cfg.scale==="Large"?48:cfg.scale==="Small"?30:40
    readonly property int stride: iconSize+(labels?(cfg.compact?22:38):(cfg.compact?10:20))
    readonly property int breadth: Math.max(vertical && labels?82:0,iconSize+(labels?44:23))
    readonly property int room: vertical?(screen?.height||768)-148:(screen?.width||1024)-26
    readonly property int span: Math.min(Math.max(80,room),Math.max(1,items.length)*stride+18)
    readonly property bool folded: !!cfg.auto && !edgeHover.hovered
    readonly property int thick: folded?5:breadth+13
    anchors.left: vertical ? startEdge : cfg.align==="Start"
    anchors.right: vertical ? !startEdge : cfg.align==="End"
    anchors.top: vertical ? cfg.align==="Start" : startEdge
    anchors.bottom: vertical ? cfg.align==="End" : !startEdge
    margins.top: vertical && cfg.align==="Start"?70:0
    margins.bottom: vertical && cfg.align==="End"?70:0
    implicitWidth: vertical?thick:span
    implicitHeight: vertical?span:thick
    exclusiveZone: cfg.auto?0:thick
    color:"transparent"
    signal apps()
    signal center()
    signal power()
    readonly property var installed: DesktopEntries.applications.values
    readonly property var items: {
        if (!Array.isArray(cfg.order)) return catalog.filter(a=>cfg[a[0]]!==false)
        const result=[]
        for (const key of cfg.order) {
            if (typeof key!=="string") continue
            const built=catalog.find(a=>a[0]===key)
            if (built) result.push(built)
            else if (key.startsWith("app:")) {
                const app=installed.find(a=>!a.noDisplay && (a.id===key.slice(4) || a.id===key.slice(4)+".desktop"))
                if (app) result.push([app.name,"",Tint.accent,null,app])
            }
        }
        return result.length?result:[catalog[0]]
    }
    property var catalog:[
        ["Apps","\uf00a",Tint.accent,""],
        ["Files","\uf07c",Tint.icon("#81ccff","#146997"),"drift-files"],
        ["Firefox","\uf269",Tint.icon("#ffae77","#9e4b1b"),"firefox"],
        ["Editor","\uf044",Tint.icon("#96e6d2","#147465"),"drift-editor"],
        ["Terminal","\uf120",Tint.icon("#d0d9fd","#655095"),"drift-terminal"],
        ["Software","\uf290",Tint.icon("#f1afd3","#a64061"),"gnome-software"],
        ["Overview","\uf009",Tint.icon("#95d8ef","#146997"),"overview"],
        ["Settings","\uf013",Tint.icon("#c8b7fc","#655095"),"settings"],
        ["Power","\uf011",Tint.icon("#ffbfac","#a03837"),"power"]]
    HoverHandler { id:edgeHover }
    Rectangle {
        visible:dock.folded
        anchors.centerIn:parent
        width:dock.vertical?3:64; height:dock.vertical?64:3
        radius:2; color:Tint.accent
    }
    Glass {
        visible:!dock.folded
        x:dock.vertical && dock.startEdge?10:0
        y:!dock.vertical && dock.startEdge?10:0
        width:dock.vertical?dock.breadth:dock.span
        height:dock.vertical?dock.span:dock.breadth
        ListView {
            id:list
            anchors.fill:parent
            anchors.margins:9
            clip:true
            orientation:dock.vertical?ListView.Vertical:ListView.Horizontal
            boundsBehavior:Flickable.StopAtBounds
            model:dock.items
            WheelHandler {
                onWheel:event=>{
                    const step=event.angleDelta.y>0?-dock.stride:dock.stride
                    if (dock.vertical) list.contentY=Math.max(0,Math.min(list.contentHeight-list.height,list.contentY+step))
                    else list.contentX=Math.max(0,Math.min(list.contentWidth-list.width,list.contentX+step))
                    event.accepted=true
                }
            }
            delegate: Rectangle {
                id:cell
                required property var modelData
                width:dock.vertical?list.width:dock.stride
                height:dock.vertical?dock.stride:list.height
                color:hot.containsMouse?Tint.hover:"transparent"
                radius:Tint.cardRadius
                readonly property string appId: modelData[4]?.id || modelData[3]
                readonly property var running: dock.windows.filter(w => appId && w.app_id &&
                    [appId.toLowerCase().replace(/\.desktop$/, ""), appId.toLowerCase().replace(/^drift-/,"org.myos.drift")].includes(w.app_id.toLowerCase()))
                Rectangle {
                    visible: cell.running.length > 0
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: parent.height - 2; width: 12; height: 2; radius: 1; color: Tint.accent
                }
                Accessible.name:modelData[0]
                Accessible.role:Accessible.Button
                Accessible.onPressAction:activate()
                Item {
                    anchors.centerIn:parent
                    anchors.verticalCenterOffset:dock.labels?-8:0
                    width:dock.iconSize; height:width
                    scale:hot.containsMouse && dock.cfg.zoom!==false?1.11:1
                    Behavior on scale { NumberAnimation {duration:Tint.motion} }
                    Image {
                        id:art
                        anchors.fill:parent
                        source:cell.modelData[4] ? Quickshell.iconPath(cell.modelData[4].icon || "application-x-executable")
                            : cell.modelData[0] === "Firefox" ? Quickshell.iconPath("firefox")
                            : Qt.resolvedUrl("dock-" + cell.modelData[0] + ".svg")
                        sourceSize:Qt.size(64,64)
                        fillMode:Image.PreserveAspectFit
                    }
                    Glyph {
                        anchors.centerIn:parent
                        visible:art.status!==Image.Ready
                        font.pixelSize:dock.iconSize
                        color:cell.modelData[2]
                        text:cell.modelData[1] || cell.modelData[0].slice(0,1)
                    }
                }
                Text {
                    visible:dock.labels
                    width:parent.width-2
                    anchors.horizontalCenter:parent.horizontalCenter
                    anchors.bottom:parent.bottom
                    horizontalAlignment:Text.AlignHCenter
                    elide:Text.ElideRight
                    text:cell.modelData[0];color:Tint.text
                    font.family:Tint.face;font.pixelSize:dock.cfg.compact?10:12
                }
                MouseArea {
                    id:hot; anchors.fill:parent;hoverEnabled:true;cursorShape:Qt.PointingHandCursor
                    acceptedButtons:Qt.LeftButton|Qt.RightButton
                    onClicked:mouse=>{if(mouse.button===Qt.RightButton) Quickshell.execDetached(["drift-dock"]); else cell.activate(!!(mouse.modifiers & Qt.ShiftModifier))}
                }
                function activate(newWindow) {
                    if (!newWindow && running.length) {
                        Quickshell.execDetached(["niri","msg","action","focus-window","--id",String(running[0].id)])
                        return
                    }
                    if (modelData[4]) {modelData[4].execute();return}
                            const cmd=cell.modelData[3]
                            if (!cmd) dock.apps()
                            else if (cmd==="settings") dock.center()
                            else if (cmd==="power") dock.power()
                            else if (cmd==="overview") Quickshell.execDetached(["niri","msg","action","toggle-overview"])
                            else Quickshell.execDetached([cmd])
                    }
            }
        }
    }
}
