import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire

Scope {
    id: levels
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var audio: sink?.audio ?? null
    readonly property bool muted: audio?.muted ?? false
    readonly property int volume: audio ? Math.round(audio.volume*100) : -1
    property int light: -1
    property string osdIcon: ""
    property string osdText: ""
    property int position: -1
    property int pending: -1
    property bool silent: false
    property alias visible: popup.visible
    PwObjectTracker { objects: levels.sink ? [levels.sink] : [] }
    function show(symbol, title, progress) {
        if (silent) return
        osdIcon=symbol; osdText=title; position=progress
        hide.restart()
    }
    function showVolume() {
        if (!audio) show("\uf026","No audio output",-1)
        else show(muted?"\uf026":"\uf028", muted?"Muted":volume+"%", muted?0:volume)
    }
    function setVolume(value) {
        if (audio) {
            audio.volume=Math.min(100, Math.max(0,value))/100
            if (value>0) audio.muted=false
        }
        soundDelay.restart()
    }
    function mute() {
        if (audio) audio.muted=!audio.muted
        soundDelay.restart()
    }
    function refresh() { if (!backlight.running) { backlight.command=["brightnessctl","-m","-c","backlight","info"]; backlight.running=true } }
    function setLight(value) {
        if (light<0) { show("\uf185","No backlight control",-1); return }
        pending=Math.max(5, Math.min(100, Math.round(value)))
        if (!backlight.running) apply.start()
    }
    Component.onCompleted: refresh()
    Process {
        id: backlight
        stdout: StdioCollector {
            onStreamFinished: {
                const match=text.match(/,(\d+)% *,/)
                if (match) levels.light=Number(match[1])
                if (match && backlight.command.includes("set")) levels.show("\uf185",levels.light+"%",levels.light)
            }
        }
        onExited: code => {
            if (code!==0 && command.includes("set")) levels.show("\uf185","Brightness unavailable",-1)
            if (levels.pending>=0) apply.start()
        }
    }
    Timer { id:apply; interval:70; onTriggered:{
        if (backlight.running || levels.pending<0) return
        backlight.command=["brightnessctl","-m","-c","backlight","set",levels.pending+"%"]
        levels.pending=-1
        backlight.running=true
    }}
    Timer { id:soundDelay; interval:65; onTriggered:levels.showVolume() }
    Timer { id:hide; interval:1500 }
    PanelWindow {
        id: popup
        anchors { bottom:true }
        margins.bottom:98
        WlrLayershell.namespace:"drift-osd"
        WlrLayershell.layer: WlrLayer.Overlay
        exclusionMode:ExclusionMode.Ignore
        visible:hide.running
        mask:Region {}
        color:"transparent"; implicitWidth:262; implicitHeight:56
        Glass {
            anchors.fill:parent
            Glyph { x:22; anchors.verticalCenter:parent.verticalCenter; text:levels.osdIcon }
            Rectangle {
                x:56; y:25; width:121; height:6; radius:3; color:Tint.line; visible:levels.position>=0
                Rectangle { width:parent.width*Math.min(1,Math.max(0,levels.position)/100); height:6; radius:3; color:Tint.accent }
            }
            Text { font.family:Tint.face; x:levels.position<0?56:190; anchors.verticalCenter:parent.verticalCenter; text:levels.osdText; color:Tint.text; font.pixelSize:14; font.weight:Font.DemiBold }
        }
    }
}
