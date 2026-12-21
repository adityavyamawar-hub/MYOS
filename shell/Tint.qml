pragma Singleton
import QtQuick
import Quickshell
Singleton {
    property color accent: "#f5d58c"
    property bool dim: false
    readonly property color shade: dim ? "#66041623" : "transparent"
}
