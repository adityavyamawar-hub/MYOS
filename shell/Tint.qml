pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: scheme
    // One session palette for every Drift surface.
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
    readonly property color top: high ? raised : Qt.alpha(raised, 0.956)
    readonly property color bottom: high ? base : Qt.alpha(base, 0.946)
    readonly property color fog: high ? raised : Qt.alpha(raised, light ? 0.90 : 0.82)
    readonly property color quiet: high ? base : Qt.alpha(base, light ? 0.93 : 0.88)
    readonly property color rim: high ? text : light ? "#d6ffffff" : "#619bb7c9"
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
    readonly property int cardRadius: 18
    readonly property int panelRadius: 26
    readonly property int buttonRadius: 14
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
