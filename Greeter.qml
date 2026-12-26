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
    property color highlight: "#ffb39d"
    property color surface: "#16252c"
    property color ink: "#f6f4ea"
    property date now: new Date()
    Timer { interval:10000; running:true; repeat:true; onTriggered:root.now=new Date() }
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
            detail.text = "Incorrect sign-in. Try again."
            detail.color = "#ffb39d"
            secret.forceActiveFocus()
        }
    }
    Image {
        anchors.fill: parent
        source:"file:///usr/share/myos-drift/north-point.png"
        fillMode: Image.PreserveAspectCrop
    }
    Rectangle { anchors.fill:parent; color:"#2210252e" }
    Rectangle {
        id:card
        width:Math.min(374,root.width-32); height:Math.min(486,root.height-20)
        x:root.width>=760 ? Math.round(root.width*0.085) : (root.width-width)/2
        anchors.verticalCenter:parent.verticalCenter
        radius:18; border.color:"#60fff6e8"
        gradient:Gradient {
            GradientStop { position:0; color:"#e52a393f" }
            GradientStop { position:1; color:"#f0112028" }
        }
        ColumnLayout {
            anchors.fill:parent; anchors.margins:root.height<520?16:28; spacing:8
            RowLayout {
                Layout.fillWidth:true
                Text { text:"MyOS Drift"; font.pixelSize:17; font.weight:Font.DemiBold; color:root.highlight }
                Item { Layout.fillWidth:true }
                Text { text:Qt.formatDateTime(root.now,"ddd, d MMM"); color:"#cfdbd7"; font.pixelSize:14 }
            }
            Text { text:Qt.formatDateTime(root.now,"hh:mm"); font.pixelSize:root.height<520?36:54; font.weight:Font.Medium; color:root.ink }
            Rectangle { Layout.fillWidth:true; implicitHeight:1; color:"#40ffffff" }
            Text { text:"Sign in"; font.pixelSize:23; font.weight:Font.DemiBold; color:root.ink }
            Text { id:detail; text:root.demo?"Preview only":"Use your Drift account password"; color:"#cedad9"; font.pixelSize:14 }
            TextField {
                id: account; Accessible.name:"Username"; Layout.fillWidth: true; Layout.preferredHeight: 49; leftPadding: 14
                placeholderText: "Username"; text: root.demo ? "Preview" : "drift"
                enabled: !root.demo && !root.waiting; color: root.ink; font.pixelSize: 16
                placeholderTextColor: "#aaeff3ef"; background: Rectangle { radius: 9; color: "#44000612"; border.color: account.activeFocus ? root.highlight : "#44ffffff" }
                onAccepted: secret.forceActiveFocus()
            }
            TextField {
                id: secret; Accessible.name:"Password"; passwordMaskDelay:0; Layout.fillWidth: true; Layout.preferredHeight: 49; leftPadding: 14
                placeholderText: root.demo ? "Password entry disabled" : "Password"
                enabled: !root.demo && !root.waiting; echoMode: TextInput.Password
                color: root.ink; placeholderTextColor: "#aaeff3ef"; font.pixelSize: 16
                background: Rectangle { radius: 9; color: "#44000612"; border.color: secret.activeFocus ? root.highlight : "#44ffffff" }
                onAccepted: root.submit()
            }
            ComboBox {
                id: choose; Accessible.name:"Session"; Layout.fillWidth: true; Layout.preferredHeight: 46
                enabled: !root.demo && !root.waiting
                model: sessionModel; textRole: "name"; currentIndex: Math.max(0,sessionModel.lastIndex)
                contentItem: Text { leftPadding: 12; rightPadding:32; elide:Text.ElideRight; textFormat:Text.PlainText; text: root.demo ? "MyOS Drift" : choose.currentText; color: root.ink; verticalAlignment: Text.AlignVCenter; font.pixelSize: 15 }
                background: Rectangle { radius: 9; color: "#25ffffff" }
            }
            Button {
                Accessible.name:"Sign in"
                Layout.fillWidth: true; Layout.preferredHeight: 49
                enabled: root.demo || (!root.waiting && account.text.length && secret.text.length && choose.currentIndex>=0)
                background: Rectangle { color: root.highlight; radius: 9 }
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
