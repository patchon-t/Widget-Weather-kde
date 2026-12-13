/*
 * The popup: a Windows 11 Widgets board (acrylic, with the clock) that
 * holds a large weather card in the style of the Windows weather widget.
 */
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC
import org.kde.kirigami as Kirigami

Item {
    id: full

    property var app
    readonly property var w: app.weather
    readonly property bool dark: app.dark

    // Windows sizes are given in effective pixels; scale them with the font.
    readonly property real s: Math.max(1, Kirigami.Units.gridUnit / 18)
    function px(v) { return Math.round(v * s); }

    readonly property color boardText: dark ? "#FFFFFF" : "#1B1B1B"
    readonly property color boardText2: dark ? Qt.rgba(1, 1, 1, 0.79) : Qt.rgba(0, 0, 0, 0.62)

    property int tab: app.cfg.defaultTab
    property bool menuOpen: false

    Layout.preferredWidth: px(456)
    Layout.minimumWidth: px(456)
    Layout.maximumWidth: px(456)
    Layout.preferredHeight: implicitHeight
    Layout.minimumHeight: implicitHeight
    Layout.maximumHeight: implicitHeight

    implicitWidth: px(456)
    implicitHeight: board.implicitHeight + px(32)

    // ---- acrylic board ---------------------------------------------------
    Rectangle {
        id: acrylic
        anchors.fill: parent
        radius: full.px(8)
        color: full.dark ? Qt.rgba(0.125, 0.125, 0.125, full.app.cfg.acrylicOpacity / 100)
                         : Qt.rgba(0.953, 0.953, 0.953, full.app.cfg.acrylicOpacity / 100)
        border.width: 1
        border.color: full.dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(0, 0, 0, 0.06)

        // Luminosity layer
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            gradient: Gradient {
                GradientStop { position: 0; color: full.dark ? Qt.rgba(0.17, 0.19, 0.24, 0.30) : Qt.rgba(0.88, 0.92, 0.98, 0.35) }
                GradientStop { position: 1; color: "transparent" }
            }
        }
        // Grain
        Image {
            anchors.fill: parent
            anchors.margins: 1
            source: Qt.resolvedUrl("../images/noise.png")
            fillMode: Image.Tile
            opacity: 0.025
        }
    }

    ColumnLayout {
        id: board
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: full.px(16)
        anchors.topMargin: full.px(16)
        spacing: full.px(14)

        // ---- board header: clock like the Windows 11 Widgets board ------
        RowLayout {
            visible: full.app.cfg.showBoardHeader
            Layout.fillWidth: true
            Layout.topMargin: full.px(2)
            spacing: full.px(8)

            ColumnLayout {
                spacing: 0
                Text {
                    id: clock
                    text: Qt.formatTime(clockTimer.now, Qt.locale().timeFormat(Locale.ShortFormat))
                    color: full.boardText
                    font.family: full.app.displayFontFamily
                    font.pixelSize: full.px(26)
                    font.weight: Font.DemiBold
                }
                Text {
                    text: clockTimer.now.toLocaleDateString(Qt.locale(), "dddd d MMMM")
                    color: full.boardText2
                    font.family: full.app.fontFamily
                    font.pixelSize: full.px(12)
                }
            }
            Item { Layout.fillWidth: true }
            FluentButton {
                glyph: "arrow_clockwise"
                light: full.dark
                size: full.px(32)
                hoverColor: full.dark ? Qt.rgba(1, 1, 1, 0.06) : Qt.rgba(0, 0, 0, 0.04)
                spinning: full.w.loading
                tooltip: i18n("Refresh")
                onClicked: full.w.refresh()
            }
            FluentButton {
                glyph: "settings"
                light: full.dark
                size: full.px(32)
                hoverColor: full.dark ? Qt.rgba(1, 1, 1, 0.06) : Qt.rgba(0, 0, 0, 0.04)
                tooltip: i18n("Settings")
                onClicked: full.app.configure()
            }
        }

        // ---- weather card ---------------------------------------------
        WeatherCard {
            id: card
            Layout.fillWidth: true
            app: full.app
            board: full
        }

    }

    Timer {
        id: clockTimer
        property date now: new Date()
        interval: 1000
        running: full.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: now = new Date()
    }

    // Windows 11 widgets slide up and fade in when the board opens.
    Connections {
        target: full.app
        function onExpandedChanged() {
            if (full.app.expanded)
                openAnim.restart();
        }
    }
    ParallelAnimation {
        id: openAnim
        NumberAnimation { target: board; property: "opacity"; from: 0; to: 1; duration: 250; easing.type: Easing.OutCubic }
        NumberAnimation { target: board; property: "anchors.topMargin"; from: full.px(40); to: full.px(16); duration: 333; easing.type: Easing.OutQuint }
    }
}
