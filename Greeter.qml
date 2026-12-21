import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtQuick.Layouts

Rectangle {
    id: root
    width: 1280
    height: 800
    color: "#0f161e"
    property bool demo: Qt.application.arguments.indexOf("--test-mode") >= 0
    property bool waiting: false
    property color highlight: "#e0c56d"
    property color surface: "#2d2a21"
    property color ink: "#e9e2d4"
    function submit() {
        if (demo || waiting || !account.text || !secret.text || choose.currentIndex < 0) return
        waiting = true
        sddm.login(account.text,secret.text,choose.currentIndex)
        secret.clear()
    }
    Connections {
        target: sddm
        function onLoginFailed() {
            root.waiting = false
            detail.text = "Sign-in failed. Please try again."
            secret.forceActiveFocus()
        }
    }
    Image { anchors.fill: parent; source: "wall.jpg"; fillMode: Image.PreserveAspectCrop }
    Rectangle { anchors.fill: parent; color: "#47020a11" }
    Rectangle {
        anchors.centerIn: parent; width: 414; height: 504; radius: 32
        color: Qt.rgba(root.surface.r,root.surface.g,root.surface.b,0.93)
        border.color: Qt.rgba(root.highlight.r,root.highlight.g,root.highlight.b,0.65)
        ColumnLayout {
            anchors.fill: parent; anchors.margins: 37; spacing: 10
            Text { text: "M Y O S     /     D R I F T"; font.pixelSize: 14; font.bold: true; color: root.highlight }
            Text { text: "Welcome back"; font.pixelSize: 32; font.weight: Font.DemiBold; color: root.ink }
            Text { id: detail; text: root.demo ? "Preview only   ·   Sign-in disabled" : "Sign in to your desktop"; font.pixelSize: 15; color: root.ink }
            TextField {
                id: account; Layout.fillWidth: true; Layout.preferredHeight: 49; leftPadding: 14
                placeholderText: "Username"; text: root.demo ? "Preview" : userModel.lastUser
                enabled: !root.demo && !root.waiting; color: root.ink; font.pixelSize: 16
                placeholderTextColor: "#aaeff3ef"; background: Rectangle { radius: 13; color: "#44000612"; border.color: account.activeFocus ? root.highlight : "#44ffffff" }
                onAccepted: secret.forceActiveFocus()
            }
            TextField {
                id: secret; Layout.fillWidth: true; Layout.preferredHeight: 49; leftPadding: 14
                placeholderText: root.demo ? "Password entry disabled" : "Password"
                enabled: !root.demo && !root.waiting; echoMode: TextInput.Password
                color: root.ink; placeholderTextColor: "#aaeff3ef"; font.pixelSize: 16
                background: Rectangle { radius: 13; color: "#44000612"; border.color: secret.activeFocus ? root.highlight : "#44ffffff" }
                onAccepted: root.submit()
            }
            ComboBox {
                id: choose; Layout.fillWidth: true; Layout.preferredHeight: 46
                enabled: !root.demo && !root.waiting
                model: sessionModel; textRole: "name"; currentIndex: Math.max(0,sessionModel.lastIndex)
                contentItem: Text { leftPadding: 12; text: root.demo ? "MyOS Drift" : choose.currentText; color: root.ink; verticalAlignment: Text.AlignVCenter; font.pixelSize: 15 }
                background: Rectangle { radius: 13; color: "#25ffffff" }
            }
            Button {
                Layout.fillWidth: true; Layout.preferredHeight: 49
                enabled: root.demo || (!root.waiting && account.text.length && secret.text.length && choose.currentIndex>=0)
                background: Rectangle { color: root.highlight; radius: 16 }
                contentItem: Text { text: root.demo ? "Close preview" : root.waiting ? "Signing in…" : "Sign in"; color: "#12191c"; font.pixelSize: 16; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                onClicked: { if(root.demo) root.Window.window.close();else root.submit() }
            }
        }
    }
    Component.onCompleted: {
        if (root.demo) console.log("Drift greeter preview. Input disabled",!account.enabled && !secret.enabled)
        else if (account.text) secret.forceActiveFocus()
        else account.forceActiveFocus()
    }
}
