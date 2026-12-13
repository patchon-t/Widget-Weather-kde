// A Fluent System Icon (Microsoft fluentui-system-icons, MIT), white or near-black.
import QtQuick

Item {
    id: glyph
    property string name
    property bool light: true
    property int size: 16

    implicitWidth: size
    implicitHeight: size
    width: size
    height: size

    Image {
        anchors.fill: parent
        source: Qt.resolvedUrl("../images/glyphs/" + (glyph.light ? "light/" : "dark/") + glyph.name + ".svg")
        sourceSize.width: glyph.size * 3
        sourceSize.height: glyph.size * 3
        fillMode: Image.PreserveAspectFit
        smooth: true
    }
}
