// One detail (wind, humidity, ...) on the weather card.
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: tile

    property var owner
    property string glyph
    property string label
    property string value
    property string note: ""
    property color dotColor: "transparent"

    Layout.fillWidth: true
    Layout.preferredWidth: 1
    Layout.fillHeight: true
    implicitHeight: col.implicitHeight + owner.px(18)
    radius: owner.px(6)
    color: Qt.rgba(1, 1, 1, hover.hovered ? 0.16 : 0.10)
    border.width: 1
    border.color: Qt.rgba(1, 1, 1, 0.06)

    HoverHandler { id: hover }

    ColumnLayout {
        id: col
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: tile.owner.px(10)
        anchors.rightMargin: tile.owner.px(8)
        spacing: tile.owner.px(2)

        RowLayout {
            spacing: tile.owner.px(5)
            Layout.fillWidth: true
            Glyph { name: tile.glyph; size: tile.owner.px(14) }
            Text {
                Layout.fillWidth: true
                text: tile.label
                elide: Text.ElideRight
                color: tile.owner.fg2
                font.family: tile.owner.app.fontFamily
                font.pixelSize: tile.owner.px(12)
            }
        }
        RowLayout {
            spacing: tile.owner.px(6)
            Layout.fillWidth: true
            Rectangle {
                visible: tile.dotColor.a > 0
                width: tile.owner.px(8)
                height: width
                radius: width / 2
                color: tile.dotColor
            }
            Text {
                Layout.fillWidth: true
                text: tile.value
                elide: Text.ElideRight
                color: tile.owner.fg
                font.family: tile.owner.app.fontFamily
                font.pixelSize: tile.owner.px(15)
                font.weight: Font.DemiBold
            }
        }
        Text {
            Layout.fillWidth: true
            text: tile.note
            elide: Text.ElideRight
            color: tile.owner.fg3
            font.family: tile.owner.app.fontFamily
            font.pixelSize: tile.owner.px(11)
        }
    }
}
