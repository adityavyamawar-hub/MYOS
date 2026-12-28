import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Mpris
import "Finder.js" as Finder

PanelWindow {
    id: welcome
    required property date stamp
    required property bool protectedLogin
    required property var windows
    required property var spaces
    required property int current
    required property int unread
    required property bool quiet
    required property string link
    required property string power
    signal dismiss()
    signal apps()
    signal center()
    signal history()
    signal quietToggle()

    WlrLayershell.namespace:"drift-home"
    WlrLayershell.layer:WlrLayer.Overlay
    WlrLayershell.keyboardFocus:WlrKeyboardFocus.Exclusive
    anchors { top:true; left:true; right:true; bottom:true }
    exclusionMode:ExclusionMode.Ignore
    color:"#27061621"
    onVisibleChanged: if (visible) { offset=0; calendar.forceActiveFocus() }
    property int offset:0
    readonly property date month:new Date(stamp.getFullYear(),stamp.getMonth()+offset,1)
    readonly property var here: visible ? windows.filter(w=>w.workspace_id===current) : []
    readonly property var players: visible && Tint.layout.media!==false ? Mpris.players.values : []
    readonly property var player: players.find(p=>p.isPlaying) || players[0] || null
    readonly property bool wide: width>=685
    component Caption: Text {
        font.family:Tint.face; font.pixelSize:Tint.large?15:13
        color:Tint.secondary; elide:Text.ElideRight; textFormat:Text.PlainText
    }
    MouseArea { anchors.fill:parent; onClicked:welcome.dismiss() }
    Glass {
        id:calendar
        width:Math.min(welcome.wide?676:332,parent.width-24)
        height:Math.min(welcome.wide?398:770,parent.height-92)
        anchors.horizontalCenter:parent.horizontalCenter
        y:Tint.layout.swap ? parent.height-height-50 : 50
        Keys.onEscapePressed:welcome.dismiss()
        Keys.onLeftPressed:welcome.offset--
        Keys.onRightPressed:welcome.offset++
        MouseArea { anchors.fill:parent }
        Flickable {
            anchors.fill:parent; clip:true; contentWidth:width
            contentHeight:welcome.wide?398:770
            boundsBehavior:Flickable.StopAtBounds
            Item {
                id:dates
                x:18; y:18; width:calendar.width<332?calendar.width-36:296; height:362
                Caption {
                    y:4; width:parent.width-118; text:Qt.formatDate(welcome.month,"MMMM yyyy")
                    font.pixelSize:19; font.weight:Font.DemiBold; color:Tint.text
                }
                Row {
                    anchors.right:parent.right; spacing:4
                    Chip { width:34; height:32; icon:"\uf104"; Accessible.name:"Previous month"; onHit:welcome.offset-- }
                    Chip { width:34; height:32; icon:"\uf073"; Accessible.name:"Current month"; onHit:welcome.offset=0 }
                    Chip { width:34; height:32; icon:"\uf105"; Accessible.name:"Next month"; onHit:welcome.offset++ }
                }
                Grid {
                    y:48; columns:7
                    Repeater {
                        model:welcome.visible?49:0
                        delegate:Rectangle {
                            required property int index
                            readonly property int day:index-6-(welcome.month.getDay()+6)%7
                            readonly property bool today:index>=7 && welcome.offset===0 && day===welcome.stamp.getDate()
                            width:dates.width/7; height:33; radius:Tint.buttonRadius
                            color:today?Tint.accent:"transparent"
                            Caption {
                                anchors.centerIn:parent; font.pixelSize:14
                                color:parent.today?Tint.contrast:parent.index<7?Tint.secondary:Tint.text
                                text:parent.index<7?"MTWTFSS"[parent.index]:
                                    parent.day>0 && parent.day<=new Date(welcome.month.getFullYear(),welcome.month.getMonth()+1,0).getDate()?String(parent.day):""
                            }
                        }
                    }
                }
                Rectangle { y:292; width:parent.width; height:1; color:Tint.line }
                Row {
                    y:311; spacing:8
                    Chip { width:(dates.width-8)/2; height:42; icon:"\uf0f3"; label:welcome.unread ? "Alerts  "+welcome.unread : "Alerts"; onHit:welcome.history() }
                    Chip { width:(dates.width-8)/2; height:42; icon:"\uf186"; filled:welcome.quiet; label:welcome.quiet?"Quiet on":"Quiet off"; onHit:welcome.quietToggle() }
                }
            }
            Rectangle { visible:welcome.wide; x:331; y:20; height:355; width:1; color:Tint.line }
            Item {
                id:desk
                x:welcome.wide?350:18; y:welcome.wide?18:392
                width:calendar.width-x-18
                Caption { y:5; width:parent.width-45; text:"Workspaces"; font.pixelSize:19; font.weight:Font.DemiBold; color:Tint.text }
                Chip { anchors.right:parent.right; width:34; height:32; icon:"\uf00d"; Accessible.name:"Close dashboard"; onHit:welcome.dismiss() }
                ListView {
                    y:44; width:parent.width; height:34; spacing:6; clip:true
                    orientation:ListView.Horizontal
                    model:welcome.visible ? welcome.spaces : []
                    currentIndex:welcome.spaces.findIndex(s=>s.id===welcome.current)
                    delegate:Chip {
                        required property var modelData
                        height:34; label:Finder.workspaceName(modelData).slice(0,15)
                        filled:welcome.current===modelData.id
                        onHit:Quickshell.execDetached(["niri","msg","action","focus-workspace",String(modelData.idx)])
                    }
                }
                ListView {
                    id:running; y:88; width:parent.width; height:welcome.player?108:159
                    spacing:4; clip:true; model:welcome.here
                    delegate:Rectangle {
                        id:entry
                        required property var modelData
                        width:running.width; height:48; radius:Tint.buttonRadius
                        color:hover.containsMouse || activeFocus ? Tint.hover : Tint.chip
                        activeFocusOnTab:true
                        function selectWindow() {
                            welcome.dismiss()
                            Quickshell.execDetached(["niri","msg","action","focus-window","--id",String(modelData.id)])
                        }
                        Accessible.name:title.text; Accessible.role:Accessible.Button
                        Accessible.onPressAction:selectWindow()
                        Keys.onReturnPressed:selectWindow()
                        Glyph { x:12; anchors.verticalCenter:parent.verticalCenter; text:entry.modelData.is_focused?"\uf192":"\uf2d0"; font.pixelSize:15 }
                        Caption { id:title; x:42; width:parent.width-58; anchors.verticalCenter:parent.verticalCenter; color:Tint.text; text:entry.modelData.title || entry.modelData.app_id || "Untitled" }
                        MouseArea { id:hover; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor; onClicked:entry.selectWindow() }
                    }
                    Column {
                        visible:!running.count; anchors.centerIn:parent; spacing:8
                        Caption { text:"No open windows" }
                        Chip { anchors.horizontalCenter:parent.horizontalCenter; label:"Open an app"; size:13; onHit:welcome.apps() }
                    }
                }
                Rectangle {
                    id:now; visible:!!welcome.player; y:203; width:parent.width; height:57
                    color:Tint.wash; radius:Tint.buttonRadius
                    Caption { x:11; y:9; width:parent.width-146; color:Tint.text; text:welcome.player?.trackTitle || welcome.player?.identity || "" }
                    Caption { x:11; y:29; width:parent.width-146; text:welcome.player?.trackArtist || welcome.player?.identity || "" }
                    Row {
                        anchors.right:parent.right; anchors.rightMargin:8; y:10; spacing:4
                        Chip { icon:"\uf048"; enabled:!!welcome.player?.canGoPrevious; Accessible.name:"Previous track"; onHit:welcome.player?.previous() }
                        Chip { icon:welcome.player?.isPlaying?"\uf04c":"\uf04b"; filled:true; enabled:!!welcome.player?.canTogglePlaying; Accessible.name:"Play or pause"; onHit:welcome.player?.togglePlaying() }
                        Chip { icon:"\uf051"; enabled:!!welcome.player?.canGoNext; Accessible.name:"Next track"; onHit:welcome.player?.next() }
                    }
                }
                Caption { y:270; width:parent.width; text:welcome.link+"   ·   "+welcome.power+(welcome.protectedLogin?"":"   ·   Live session") }
                Rectangle { y:292; width:parent.width; height:1; color:Tint.line }
                Row {
                    y:311; spacing:8
                    Chip { width:(desk.width-8)/2; height:42; icon:"\uf00a"; label:"Apps"; onHit:welcome.apps() }
                    Chip { width:(desk.width-8)/2; height:42; icon:"\uf1de"; label:"Controls"; onHit:welcome.center() }
                }
            }
        }
    }
}
