// Subtle icon button (Windows 11 "subtle" button style).
import QtQuick
import QtQuick.Controls as QQC

Item {
    id: btn

    property string glyph
    property bool light: true
    property int size: 32
    property real glyphSize: Math.round(size / 2)
    property color hoverColor: Qt.rgba(1, 1, 1, 0.08)
    property bool spinning: false
    property string tooltip: ""

    signal clicked()

    implicitWidth: size
    implicitHeight: size

    Rectangle {
        anchors.fill: parent
        radius: 4
        color: mouse.pressed ? Qt.rgba(btn.hoverColor.r, btn.hoverColor.g, btn.hoverColor.b, btn.hoverColor.a * 0.6)
                             : (mouse.containsMouse ? btn.hoverColor : "transparent")
        Behavior on color { ColorAnimation { duration: 83 } }
    }

    Glyph {
        id: icon
        anchors.centerIn: parent
        name: btn.glyph
        light: btn.light
        size: btn.glyphSize
        opacity: mouse.pressed ? 0.62 : 1

        RotationAnimation on rotation {
            running: btn.spinning
            from: 0; to: 360
            duration: 900
            loops: Animation.Infinite
            onStopped: icon.rotation = 0
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: btn.clicked()
    }

    QQC.ToolTip.visible: tooltip.length > 0 && mouse.containsMouse
    QQC.ToolTip.delay: 600
    QQC.ToolTip.text: tooltip
}
