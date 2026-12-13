/*
 * Large weather card in the style of the Windows 11 weather widget:
 * condition-coloured background, location, big temperature with a
 * °C | °F switch, details, hourly / daily forecast and a link to the
 * full forecast.
 */
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC
import org.kde.kirigami as Kirigami

Item {
    id: card

    property var app
    property var board
    readonly property var w: app.weather
    function px(v) { return board.px(v); }

    readonly property color fg: "#FFFFFF"
    readonly property color fg2: Qt.rgba(1, 1, 1, 0.80)
    readonly property color fg3: Qt.rgba(1, 1, 1, 0.62)

    implicitHeight: content.implicitHeight + px(32)

    // Background colours by condition and day / night, like the MSN weather cards.
    function colors(code, isDay) {
        if (code >= 95) return ["#262A44", "#4F5579"];
        if (code >= 71 && code <= 77 || code === 85 || code === 86)
            return isDay ? ["#5F7FA8", "#A7BCD7"] : ["#26324A", "#56688A"];
        if (code >= 51)
            return isDay ? ["#2E4A69", "#6683A3"] : ["#141C2B", "#364660"];
        if (code === 45 || code === 48)
            return isDay ? ["#647585", "#A2AFBC"] : ["#232A33", "#4D5966"];
        if (code === 3)
            return isDay ? ["#526A84", "#8DA2B8"] : ["#1A2131", "#414E67"];
        if (code === 1 || code === 2)
            return isDay ? ["#1F64B5", "#6DA2DA"] : ["#0E1834", "#2D4475"];
        return isDay ? ["#1366CE", "#55A6EE"] : ["#0A1430", "#233E78"];
    }
    readonly property var grad: colors(w.current.code, w.current.isDay)

    Rectangle {
        id: bg
        anchors.fill: parent
        radius: card.px(8)
        gradient: Gradient {
            GradientStop { position: 0.0; color: card.grad[0]; Behavior on color { ColorAnimation { duration: 400 } } }
            GradientStop { position: 1.0; color: card.grad[1]; Behavior on color { ColorAnimation { duration: 400 } } }
        }
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.10)
    }
    // Soft light from the top-right, where the sun would be.
    Rectangle {
        anchors.fill: parent
        radius: bg.radius
        opacity: card.w.current.isDay ? 0.35 : 0.18
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.22) }
        }
    }

    ColumnLayout {
        id: content
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: card.px(16)
        spacing: card.px(12)

        // ---- header: location and "more" button -------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: card.px(6)
            Glyph {
                name: "location"
                size: card.px(16)
            }
            Text {
                Layout.fillWidth: true
                text: card.w.locationName.length ? card.w.locationName : i18n("Weather")
                elide: Text.ElideRight
                color: card.fg
                font.family: card.app.fontFamily
                font.pixelSize: card.px(14)
                font.weight: Font.DemiBold
            }
            FluentButton {
                glyph: "more_horizontal"
                size: card.px(28)
                hoverColor: Qt.rgba(1, 1, 1, 0.12)
                tooltip: i18n("More options")
                onClicked: menu.open()

                QQC.Popup {
                    id: menu
                    y: parent.height + card.px(4)
                    x: parent.width - width
                    padding: card.px(4)
                    modal: false
                    closePolicy: QQC.Popup.CloseOnEscape | QQC.Popup.CloseOnPressOutside
                    background: Rectangle {
                        radius: card.px(8)
                        color: card.app.dark ? "#2C2C2C" : "#F9F9F9"
                        border.color: card.app.dark ? Qt.rgba(0, 0, 0, 0.35) : Qt.rgba(0, 0, 0, 0.10)
                    }
                    contentItem: ColumnLayout {
                        spacing: 0
                        MenuEntry { owner: card; label: i18n("Refresh"); onTriggered: { menu.close(); card.w.refresh(); } }
                        MenuEntry {
                            owner: card
                            label: card.w.fahrenheit ? i18n("Show in Celsius") : i18n("Show in Fahrenheit")
                            onTriggered: { menu.close(); card.app.setConfig("temperatureUnit", card.w.fahrenheit ? 0 : 1); }
                        }
                        MenuEntry { owner: card; label: i18n("See full forecast"); onTriggered: { menu.close(); card.app.openForecast(); } }
                        MenuEntry { owner: card; label: i18n("Customize widget"); onTriggered: { menu.close(); card.app.configure(); } }
                    }
                }
            }
        }

        // ---- current conditions -----------------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: card.px(12)

            WeatherIcon {
                source: card.w.iconSource
                Layout.preferredWidth: card.px(88)
                Layout.preferredHeight: card.px(88)
                Layout.alignment: Qt.AlignVCenter
            }

            RowLayout {
                spacing: card.px(2)
                Layout.alignment: Qt.AlignVCenter
                Text {
                    text: card.w.hasData ? Math.round(card.w.current.temp) : "--"
                    color: card.fg
                    font.family: card.app.displayFontFamily
                    font.pixelSize: card.px(56)
                    font.weight: Font.Normal
                    Layout.alignment: Qt.AlignTop
                }
                // °C | °F switch
                Row {
                    Layout.alignment: Qt.AlignTop
                    Layout.topMargin: card.px(12)
                    spacing: card.px(4)
                    UnitSwitch { owner: card; label: "°C"; selected: !card.w.fahrenheit; onPicked: card.app.setConfig("temperatureUnit", 0) }
                    Text { text: "|"; color: card.fg3; font.pixelSize: card.px(16); font.family: card.app.fontFamily }
                    UnitSwitch { owner: card; label: "°F"; selected: card.w.fahrenheit; onPicked: card.app.setConfig("temperatureUnit", 1) }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                spacing: card.px(2)
                Text {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignRight
                    text: card.w.hasData ? card.w.conditionText : ""
                    color: card.fg
                    elide: Text.ElideRight
                    font.family: card.app.fontFamily
                    font.pixelSize: card.px(16)
                    font.weight: Font.DemiBold
                }
                Text {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignRight
                    text: card.w.hasData ? i18n("Feels like %1", card.w.deg(card.w.current.feels)) : ""
                    color: card.fg2
                    font.family: card.app.fontFamily
                    font.pixelSize: card.px(13)
                }
                Text {
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignRight
                    text: card.w.hasData ? i18n("H %1  L %2", card.w.deg(card.w.current.high), card.w.deg(card.w.current.low)) : ""
                    color: card.fg2
                    font.family: card.app.fontFamily
                    font.pixelSize: card.px(13)
                }
            }
        }

        // ---- summary sentence ------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            visible: card.w.hasData
            spacing: card.px(8)
            WeatherIcon {
                source: Qt.resolvedUrl("../images/weather/" + (card.w.summaryRain ? "umbrella_rain" : "sun") + ".png")
                Layout.preferredWidth: card.px(18)
                Layout.preferredHeight: card.px(18)
            }
            Text {
                Layout.fillWidth: true
                text: card.w.summary
                color: card.fg
                wrapMode: Text.WordWrap
                font.family: card.app.fontFamily
                font.pixelSize: card.px(13)
            }
        }

        // ---- details ----------------------------------------------------
        GridLayout {
            Layout.fillWidth: true
            visible: card.w.hasData
            columns: 3
            rowSpacing: card.px(6)
            columnSpacing: card.px(6)

            DetailTile {
                owner: card
                glyph: "leaf_two"
                label: i18n("Air quality")
                value: card.w.current.aqi >= 0 ? String(card.w.current.aqi) : "–"
                note: card.w.aqiText(card.w.current.aqi)
                dotColor: card.w.current.aqi >= 0 ? card.w.aqiColor(card.w.current.aqi) : "transparent"
            }
            DetailTile {
                owner: card
                glyph: "weather_squalls"
                label: i18n("Wind")
                value: card.w.windText(card.w.current.wind)
                note: card.w.windDirText(card.w.current.windDir)
            }
            DetailTile {
                owner: card
                glyph: "drop"
                label: i18n("Humidity")
                value: Math.round(card.w.current.humidity) + "%"
                note: i18n("Dew point %1", card.w.deg(card.w.current.dewPoint))
            }
            DetailTile {
                owner: card
                glyph: "eye"
                label: i18n("Visibility")
                value: card.w.visibilityText(card.w.current.visibility)
            }
            DetailTile {
                owner: card
                glyph: "gauge"
                label: i18n("Pressure")
                value: card.w.pressureText(card.w.current.pressure)
            }
            DetailTile {
                owner: card
                glyph: "weather_sunny_high"
                label: i18n("UV index")
                value: card.w.current.uv >= 0 ? String(Math.round(card.w.current.uv)) : "–"
                note: card.w.uvText(card.w.current.uv)
            }
        }

        // ---- tabs -------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Layout.topMargin: card.px(2)
            visible: card.w.hasData
            spacing: card.px(18)
            TabLabel { owner: card; label: i18n("Hourly"); selected: card.board.tab === 0; onPicked: card.board.tab = 0 }
            TabLabel { owner: card; label: i18n("Daily"); selected: card.board.tab === 1; onPicked: card.board.tab = 1 }
            Item { Layout.fillWidth: true }
        }

        // ---- forecast -----------------------------------------------------
        RowLayout {
            id: forecastRow
            Layout.fillWidth: true
            visible: card.w.hasData
            spacing: card.px(4)

            Repeater {
                model: card.board.tab === 0 ? card.w.hourly.slice(0, 6) : card.w.daily.slice(0, 6)
                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    implicitHeight: col.implicitHeight + card.px(16)
                    radius: card.px(6)
                    color: hover.hovered ? Qt.rgba(1, 1, 1, 0.14)
                                         : (index === 0 && card.board.tab === 1 ? Qt.rgba(1, 1, 1, 0.10) : "transparent")
                    HoverHandler { id: hover }

                    ColumnLayout {
                        id: col
                        anchors.centerIn: parent
                        spacing: card.px(4)
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: modelData.label
                            color: card.fg2
                            font.family: card.app.fontFamily
                            font.pixelSize: card.px(12)
                        }
                        WeatherIcon {
                            Layout.alignment: Qt.AlignHCenter
                            source: card.w.imageFor(modelData.code, card.board.tab === 0 ? modelData.isDay : true)
                            Layout.preferredWidth: card.px(34)
                            Layout.preferredHeight: card.px(34)
                        }
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            text: card.board.tab === 0 ? card.w.deg(modelData.temp) : card.w.deg(modelData.high)
                            color: card.fg
                            font.family: card.app.fontFamily
                            font.pixelSize: card.px(14)
                            font.weight: Font.DemiBold
                        }
                        Text {
                            Layout.alignment: Qt.AlignHCenter
                            visible: card.board.tab === 1
                            text: card.board.tab === 1 ? card.w.deg(modelData.low) : ""
                            color: card.fg3
                            font.family: card.app.fontFamily
                            font.pixelSize: card.px(13)
                        }
                        Row {
                            Layout.alignment: Qt.AlignHCenter
                            spacing: card.px(2)
                            opacity: modelData.pop > 0 ? 1 : 0
                            Glyph { name: "drop"; size: card.px(11); anchors.verticalCenter: parent.verticalCenter }
                            Text {
                                text: modelData.pop + "%"
                                color: card.fg2
                                font.family: card.app.fontFamily
                                font.pixelSize: card.px(11)
                            }
                        }
                    }
                }
            }
        }

        // ---- loading / error state -----------------------------------------
        ColumnLayout {
            Layout.fillWidth: true
            visible: !card.w.hasData
            Layout.topMargin: card.px(8)
            Layout.bottomMargin: card.px(8)
            spacing: card.px(10)
            QQC.BusyIndicator {
                Layout.alignment: Qt.AlignHCenter
                running: card.w.loading
                visible: card.w.loading
            }
            Text {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: card.w.error.length ? i18n("Couldn't get the weather (%1). Check your connection.", card.w.error)
                                          : i18n("Getting the latest weather…")
                color: card.fg
                font.family: card.app.fontFamily
                font.pixelSize: card.px(13)
            }
        }

        // ---- footer ---------------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: card.px(6)
            Text {
                Layout.fillWidth: true
                text: card.w.hasData ? i18n("Updated %1", card.w.timeLabel(card.w.lastUpdated)) : ""
                color: card.fg3
                elide: Text.ElideRight
                font.family: card.app.fontFamily
                font.pixelSize: card.px(11)
            }
            Item {
                implicitWidth: linkRow.implicitWidth + card.px(16)
                implicitHeight: linkRow.implicitHeight + card.px(10)
                Rectangle {
                    anchors.fill: parent
                    radius: card.px(4)
                    color: linkMouse.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : "transparent"
                }
                Row {
                    id: linkRow
                    anchors.centerIn: parent
                    spacing: card.px(6)
                    Text {
                        text: i18n("See full forecast")
                        color: card.fg
                        font.family: card.app.fontFamily
                        font.pixelSize: card.px(13)
                        font.weight: Font.DemiBold
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Glyph { name: "open"; size: card.px(14); anchors.verticalCenter: parent.verticalCenter }
                }
                MouseArea {
                    id: linkMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: card.app.openForecast()
                }
            }
        }
    }

    // ---- small inline components --------------------------------------------
    component UnitSwitch: Text {
        property var owner
        property string label
        property bool selected
        signal picked()
        text: label
        color: selected ? owner.fg : owner.fg3
        font.family: owner.app.fontFamily
        font.pixelSize: owner.px(16)
        font.weight: selected ? Font.DemiBold : Font.Normal
        MouseArea {
            anchors.fill: parent
            anchors.margins: -owner.px(3)
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.picked()
        }
    }

    component TabLabel: Item {
        property var owner
        id: tabItem
        property string label
        property bool selected
        signal picked()
        implicitWidth: tabText.implicitWidth
        implicitHeight: tabText.implicitHeight + owner.px(8)
        Text {
            id: tabText
            text: tabItem.label
            color: tabItem.selected ? owner.fg : owner.fg2
            font.family: owner.app.fontFamily
            font.pixelSize: owner.px(14)
            font.weight: tabItem.selected ? Font.DemiBold : Font.Normal
        }
        Rectangle {
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            width: tabItem.selected ? owner.px(16) : 0
            height: owner.px(3)
            radius: height / 2
            color: owner.fg
            Behavior on width { NumberAnimation { duration: 167; easing.type: Easing.OutCubic } }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: tabItem.picked()
        }
    }

    component MenuEntry: Rectangle {
        property var owner
        id: entry
        property string label
        signal triggered()
        Layout.fillWidth: true
        implicitWidth: entryText.implicitWidth + owner.px(48)
        implicitHeight: owner.px(34)
        radius: owner.px(4)
        color: entryMouse.containsMouse ? (owner.app.dark ? Qt.rgba(1, 1, 1, 0.06) : Qt.rgba(0, 0, 0, 0.04)) : "transparent"
        Text {
            id: entryText
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: owner.px(12)
            text: entry.label
            color: owner.app.dark ? "#FFFFFF" : "#1B1B1B"
            font.family: owner.app.fontFamily
            font.pixelSize: owner.px(13)
        }
        MouseArea {
            id: entryMouse
            anchors.fill: parent
            hoverEnabled: true
            onClicked: entry.triggered()
        }
    }
}
