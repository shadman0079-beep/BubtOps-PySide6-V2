import QtQuick
import QtQuick.Controls

// Slim cyan scrollbar matching the original BUBTAMS history-list design.
ScrollBar {
    id: control

    policy: ScrollBar.AsNeeded
    active: true
    interactive: true
    width: 7
    minimumSize: 0.07
    padding: 0

    background: Rectangle {
        color: "transparent"
        radius: width / 2
    }

    contentItem: Rectangle {
        radius: width / 2
        color: control.pressed ? "#8AF7FF" : control.hovered ? "#38DCEB" : "#20C5D8"
        opacity: control.active || control.hovered ? 1.0 : 0.88
        border.width: 0

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 1
            radius: 1
            color: "#BFFFFFFF"
            opacity: 0.42
        }
    }
}
