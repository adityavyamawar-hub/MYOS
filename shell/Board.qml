import QtQuick
import Quickshell
import Quickshell.Wayland
import "Finder.js" as Finder

Sheet {
    id:board
    required property var spaces
    required property var windows
    required property int current
    centered:true; boxWidth:940; boxHeight:478
    WlrLayershell.namespace:"myos-drift-board"
    property int selected:0
    onOpened:{
        selected=Math.max(0,spaces.findIndex(s=>s.id===current))
        cards.forceActiveFocus()
        cards.positionViewAtIndex(selected,ListView.Contain)
    }
    function enter(w) {
        if (!w) return
        visible=false
        Quickshell.execDetached(["niri","msg","action","focus-workspace",String(w.idx)])
    }
    component Heading:Text {
        font.family:Tint.face; font.pixelSize:15; color:Tint.text
        elide:Text.ElideRight; textFormat:Text.PlainText
    }
    Heading { x:22; y:21; text:"Workspaces"; font.pixelSize:22; font.weight:Font.DemiBold }
    Chip { x:parent.width-200; y:15; width:134; label:"Live previews"; icon:"\uf009"; size:13
        onHit:{board.visible=false;Quickshell.execDetached(["niri","msg","action","toggle-overview"])} }
    Chip { x:parent.width-56; y:15; icon:"\uf00d"; Accessible.name:"Close"; onHit:board.visible=false }
    ListView {
        id:cards
        x:20; y:74; width:parent.width-40; height:parent.height-y-56
        orientation:ListView.Horizontal; spacing:12; clip:true
        model:board.visible?board.spaces:[]
        currentIndex:board.selected
        keyNavigationEnabled:false
        Keys.onLeftPressed:board.selected=Math.max(0,board.selected-1)
        Keys.onRightPressed:board.selected=Math.min(count-1,board.selected+1)
        Keys.onReturnPressed:board.enter(board.spaces[board.selected])
        Keys.onEnterPressed:board.enter(board.spaces[board.selected])
        Keys.onEscapePressed:board.visible=false
        delegate:Rectangle {
            id:tile
            required property var modelData
            required property int index
            property var apps:board.windows.filter(w=>w.workspace_id===modelData.id)
            width:(cards.width-(columns-1)*12)/columns; height:cards.height
            readonly property int columns:Math.max(1,Math.min(3,Math.floor(cards.width/235)))
            radius:Tint.panelRadius; color:modelData.id===board.current?Tint.wash:Tint.rail
            border.color:index===board.selected?Tint.accent:Tint.line
            border.width:index===board.selected?2:1
            Item {
                x:12; y:12; width:parent.width-24; height:102; clip:true
                Image { anchors.fill:parent; source:Tint.layout.uri || "file:///usr/share/myos-drift/cove.png"; sourceSize.width:480; fillMode:Image.PreserveAspectCrop }
                Rectangle { anchors.fill:parent; color:cover.containsMouse?"#40051524":"#79051524" }
                Heading { x:14; y:13; width:parent.width-25; color:"white"; font.pixelSize:19; font.weight:Font.Bold; text:Finder.workspaceName(tile.modelData) }
                Heading { x:14; y:65; color:"white"; text:(tile.modelData.id===board.current?"Here    ·    ":"")+tile.apps.length+(tile.apps.length===1?" window":" windows") }
                MouseArea { id:cover;anchors.fill:parent;hoverEnabled:true;cursorShape:Qt.PointingHandCursor;onClicked:board.enter(tile.modelData) }
            }
            ListView {
                id:items
                x:12; y:127; height:parent.height-y-12; width:parent.width-24; spacing:6; clip:true
                model:tile.apps
                delegate:Rectangle {
                    id:line
                    required property var modelData
                    width:items.width; height:50; radius:Tint.buttonRadius
                    color:hot.containsMouse || activeFocus ? Tint.hover : Tint.chip
                    activeFocusOnTab:true
                    Accessible.role:Accessible.Button; Accessible.name:caption.text
                    function focusApp() {
                        const target=String(modelData.id)
                        board.visible=false
                        Quickshell.execDetached(["niri","msg","action","focus-window","--id",target])
                    }
                    Accessible.onPressAction:focusApp()
                    Keys.onReturnPressed:focusApp()
                    Glyph { x:10; y:14; text:line.modelData.is_focused?"\uf192":"\uf2d0"; font.pixelSize:16 }
                    Heading { id:caption; x:38;y:6;width:parent.width-112;text:line.modelData.title || "Untitled" }
                    Heading { x:38;y:27;width:parent.width-112;text:line.modelData.app_id || "Window";color:Tint.secondary;font.pixelSize:12 }
                    MouseArea { id:hot; anchors.fill:parent; hoverEnabled:true; cursorShape:Qt.PointingHandCursor; onClicked:line.focusApp() }
                    Chip {
                        anchors.right:parent.right; anchors.rightMargin:7; anchors.verticalCenter:parent.verticalCenter
                        width:62; height:32; size:13
                        label:line.modelData.is_floating ? "Tile" : "Float"
                        Accessible.name:label+" "+caption.text
                        onHit:Quickshell.execDetached(["niri","msg","action","toggle-window-floating","--id",String(line.modelData.id)])
                    }
                }
                Chip { visible:!items.count; anchors.centerIn:parent; label:"Go here"; onHit:board.enter(tile.modelData) }
            }
        }
    }
    Heading { x:24; y:parent.height-36; width:parent.width-48; color:Tint.secondary; font.pixelSize:13
        text:"←  →   Choose a workspace       Enter   Switch       Super + Tab   Drag live windows" }
}
