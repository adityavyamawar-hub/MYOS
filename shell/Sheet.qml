import QtQuick
import Quickshell
import Quickshell.Wayland
PanelWindow {
    id: sheet
    visible: false
    anchors { top:true; bottom:true; left:true; right:true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    property int boxWidth: 392
    property int boxHeight: 498
    property bool centered: false
    default property alias panelContent: body.data
    signal opened()
    color: "#39020d19"
    onVisibleChanged: if (visible) { body.forceActiveFocus(); opened() }
    property Item scaffold: Item {
        parent: sheet.contentItem
        anchors.fill: parent
        MouseArea { anchors.fill: parent; onClicked: sheet.visible = false }
        Glass {
            id: body
            LayoutMirroring.enabled: Tint.rtl
            LayoutMirroring.childrenInherit: true
            focus: true
            Keys.onEscapePressed: sheet.visible = false
            width: Math.min(sheet.boxWidth, parent.width-24)
            height: Math.min(sheet.boxHeight, parent.height-34)
            x: sheet.centered ? (parent.width-width)/2 : Tint.rtl ? 16 : parent.width-width-16
            y: sheet.centered ? (parent.height-height)/2 : Math.min(65, parent.height-height-12)
            MouseArea { anchors.fill: parent }
        }
    }
}
