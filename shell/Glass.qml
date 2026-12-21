import QtQuick
Rectangle {
    radius:Tint.panelRadius
    gradient: Gradient {
        GradientStop { position: 0; color: Tint.top; Behavior on color { ColorAnimation { duration:Tint.motion } } }
        GradientStop { position: 1; color: Tint.bottom; Behavior on color { ColorAnimation { duration:Tint.motion } } }
    }
    border.color: Tint.rim
    Behavior on border.color { ColorAnimation { duration: Tint.motion } }
}
