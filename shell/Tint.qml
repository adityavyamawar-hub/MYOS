pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: scheme
    // One session palette for every Drift surface.
    property var layout: ({})
    readonly property bool solid: high || layout.glass==="Solid"
    readonly property bool transparentBar: !solid && layout.transparentBar!==false
    readonly property bool clearGlass: layout.glass==="Clear"
    readonly property int rounding: layout.curve==="Square"?3:layout.curve==="Soft"?9:20
    FileView {
        path: Quickshell.env("HOME") + "/.config/drift/layout.json"
        watchChanges:true
        preload:true
        printErrors:false
        onFileChanged:reload()
        onLoaded:{try { const data=JSON.parse(text()); if(data && typeof data==="object") scheme.layout=data } catch(e){}}
    }
    property var values: ({})
    readonly property bool light: !!values.light
    readonly property bool dim: !!values.dim
    readonly property string choice: values.choice || "Wallpaper"
    readonly property color accent: values.accent || "#e0c56d"
    readonly property color contrast: values.on || "#122231"
    readonly property color text: values.ink || "#f1f7fb"
    readonly property color secondary: values.muted || "#bbd0de"
    readonly property color base: values.base || "#152939"
    readonly property color raised: values.raised || "#213b4c"
    readonly property color field: values.field || "#10222f"
    readonly property color top: solid ? raised : Qt.alpha(raised, clearGlass ? 0.74 : 0.938)
    readonly property color bottom: solid ? base : Qt.alpha(base, clearGlass ? 0.78 : 0.946)
    readonly property color fog: solid ? raised : Qt.alpha(raised, clearGlass ? 0.74 : light ? 0.90 : 0.82)
    readonly property color quiet: solid ? base : Qt.alpha(base, clearGlass ? 0.78 : light ? 0.93 : 0.88)
    readonly property color rim: high ? text : light ? "#d6ffffff" : "#4ac4dcde"
    readonly property color line: high ? text : Qt.alpha(text,light ? 0.16 : 0.20)
    readonly property color wash: Qt.alpha(accent,light ? 0.11 : 0.16)
    readonly property color panel: high ? base : light ? "#b4ffffff" : "#13d8eaff"
    readonly property color hover: Qt.alpha(accent,light ? 0.16 : 0.22)
    readonly property color chip: Qt.alpha(text,light ? 0.075 : 0.09)
    readonly property color rail: high ? base : light ? "#1841677b" : "#30031220"
    readonly property color sea: light ? "#c6e4ee" : "#224b60"
    readonly property color tide: light ? "#c4e5e2" : "#1a4655"
    readonly property color danger: light ? "#a63437" : "#ffa69a"
    readonly property color shade: dim ? "#66041623" : "transparent"
    readonly property int gap: 12
    readonly property int step: 8
    readonly property int cardRadius: Math.min(rounding,11)
    readonly property int panelRadius: rounding
    readonly property int buttonRadius: Math.min(rounding,8)
    readonly property int motion: values.still ? 0 : 145
    readonly property bool rtl: !!values.rtl
    readonly property bool large: !!values.large
    readonly property bool high: !!values.high
    readonly property string face: "Adwaita Sans"
    function tone(name) { return values.swatches?.[name] ?? accent }
    function icon(dark, bright) { return light ? bright : dark }
    FileView {
        path: Quickshell.env("HOME") + "/.config/drift/style.json"
        watchChanges: true
        preload: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try { scheme.values = JSON.parse(text()) }
            catch (err) { console.warn("Keeping last valid Drift palette") }
        }
    }
}
