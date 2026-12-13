/*
 * Panel button, laid out like the weather button on the Windows 11 taskbar:
 * a 3D Fluent icon, the temperature on the first line and the condition
 * on the second line, with a rounded hover plate.
 */
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami

Item {
    id: compact

    property var app
    readonly property var w: app.weather
    readonly property bool vertical: app.vertical === true
    readonly property bool showCondition: !vertical && app.cfg.panelStyle === 0

    readonly property color fg: Kirigami.Theme.textColor
    readonly property int textPx: Math.max(11, Math.round(Kirigami.Units.gridUnit * 0.67))
    readonly property int pad: Math.round(Kirigami.Units.gridUnit * 0.45)
    readonly property int iconSize: vertical
                                    ? Math.min(width - 2 * pad, 32)
                                    : Math.max(16, Math.min(Math.round(height * 0.62), 32))

    Layout.minimumWidth: vertical ? -1 : row.implicitWidth + 2 * pad
    Layout.preferredWidth: Layout.minimumWidth
    Layout.maximumWidth: vertical ? Infinity : Layout.minimumWidth
    Layout.minimumHeight: vertical ? column.implicitHeight + 2 * pad : -1
    Layout.preferredHeight: Layout.minimumHeight

    // Hover / pressed plate (Windows 11 taskbar button).
    Rectangle {
        anchors.fill: parent
        anchors.margins: Math.max(2, Math.round(Kirigami.Units.smallSpacing / 2))
        radius: 4
        color: mouse.pressed ? Qt.rgba(compact.fg.r, compact.fg.g, compact.fg.b, 0.05)
                             : (mouse.containsMouse || compact.app.expanded
                                ? Qt.rgba(compact.fg.r, compact.fg.g, compact.fg.b, 0.09) : "transparent")
        border.width: (mouse.containsMouse || compact.app.expanded) ? 1 : 0
        border.color: Qt.rgba(compact.fg.r, compact.fg.g, compact.fg.b, 0.06)
        Behavior on color { ColorAnimation { duration: 83 } }
    }

    RowLayout {
        id: row
        visible: !compact.vertical
        anchors.centerIn: parent
        spacing: Math.round(Kirigami.Units.gridUnit * 0.4)

        WeatherIcon {
            source: compact.w.hasData ? compact.w.iconSource : Qt.resolvedUrl("../images/weather/sun_behind_cloud.png")
            Layout.preferredWidth: compact.iconSize
            Layout.preferredHeight: compact.iconSize
            opacity: compact.w.hasData ? 1 : 0.5
        }

        ColumnLayout {
            spacing: compact.showCondition ? -1 : 0

            Text {
                text: compact.w.hasData ? Math.round(compact.w.current.temp) + compact.w.tempUnit : "--" + compact.w.tempUnit
                color: compact.fg
                font.family: compact.app.fontFamily
                font.pixelSize: compact.textPx
                renderType: Text.NativeRendering
            }
            Text {
                visible: compact.showCondition
                text: compact.w.hasData ? compact.w.conditionText
                                        : (compact.w.error.length ? i18n("Unavailable") : i18n("Loading…"))
                color: Qt.rgba(compact.fg.r, compact.fg.g, compact.fg.b, 0.78)
                font.family: compact.app.fontFamily
                font.pixelSize: compact.textPx
                renderType: Text.NativeRendering
            }
        }
    }

    ColumnLayout {
        id: column
        visible: compact.vertical
        anchors.centerIn: parent
        spacing: 2

        WeatherIcon {
            source: compact.w.hasData ? compact.w.iconSource : Qt.resolvedUrl("../images/weather/sun_behind_cloud.png")
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: compact.iconSize
            Layout.preferredHeight: compact.iconSize
        }
        Text {
            Layout.alignment: Qt.AlignHCenter
            text: compact.w.hasData ? Math.round(compact.w.current.temp) + "°" : "--°"
            color: compact.fg
            font.family: compact.app.fontFamily
            font.pixelSize: compact.textPx
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onClicked: (event) => {
            if (event.button === Qt.MiddleButton)
                compact.w.refresh();
            else
                compact.app.expanded = !compact.app.expanded;
        }
    }
}
