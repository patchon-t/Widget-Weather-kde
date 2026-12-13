import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page

    property alias cfg_autoLocation: autoLocation.checked
    property string cfg_locationName
    property real cfg_latitude
    property real cfg_longitude
    property alias cfg_temperatureUnit: tempUnit.currentIndex
    property alias cfg_windUnit: windUnit.currentIndex
    property alias cfg_pressureUnit: pressureUnit.currentIndex
    property alias cfg_refreshMinutes: refresh.value
    property alias cfg_panelStyle: panelStyle.currentIndex
    property alias cfg_showBoardHeader: boardHeader.checked
    property alias cfg_boardTheme: boardTheme.currentIndex
    property alias cfg_acrylicOpacity: acrylic.value
    property alias cfg_defaultTab: defaultTab.currentIndex

    property var results: []
    property bool searching: false
    property string searchError: ""

    function search() {
        var q = searchField.text.trim();
        if (!q.length)
            return;
        searching = true;
        searchError = "";
        var lang = Qt.locale().name.substr(0, 2);
        var xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function () {
            if (xhr.readyState !== XMLHttpRequest.DONE)
                return;
            searching = false;
            if (xhr.status !== 200) {
                searchError = i18n("Search failed. Check your connection.");
                results = [];
                return;
            }
            try {
                var j = JSON.parse(xhr.responseText);
                results = j.results || [];
                if (!results.length)
                    searchError = i18n("No places found.");
            } catch (e) {
                results = [];
                searchError = i18n("Search failed.");
            }
        };
        xhr.open("GET", "https://geocoding-api.open-meteo.com/v1/search?count=10&format=json&language="
                 + lang + "&name=" + encodeURIComponent(q));
        xhr.send();
    }

    Kirigami.FormLayout {
        QQC2.CheckBox {
            id: autoLocation
            Kirigami.FormData.label: i18n("Location:")
            text: i18n("Detect my location automatically (by IP address)")
        }

        QQC2.Label {
            visible: !autoLocation.checked
            text: page.cfg_locationName.length
                  ? i18n("%1  (%2, %3)", page.cfg_locationName, page.cfg_latitude.toFixed(2), page.cfg_longitude.toFixed(2))
                  : i18n("No place chosen yet")
            font.bold: true
        }

        RowLayout {
            visible: !autoLocation.checked
            Kirigami.FormData.label: i18n("Find a place:")
            QQC2.TextField {
                id: searchField
                Layout.preferredWidth: Kirigami.Units.gridUnit * 14
                placeholderText: i18n("City name, e.g. Bangkok")
                onAccepted: page.search()
            }
            QQC2.Button {
                icon.name: "search"
                text: i18n("Search")
                enabled: !page.searching
                onClicked: page.search()
            }
            QQC2.BusyIndicator {
                running: page.searching
                visible: page.searching
                Layout.preferredHeight: searchField.height
            }
        }

        QQC2.Label {
            visible: !autoLocation.checked && page.searchError.length > 0
            text: page.searchError
            color: Kirigami.Theme.negativeTextColor
        }

        ColumnLayout {
            visible: !autoLocation.checked && page.results.length > 0
            Layout.preferredWidth: Kirigami.Units.gridUnit * 22
            spacing: 0
            Repeater {
                model: page.results
                delegate: QQC2.ItemDelegate {
                    required property var modelData
                    Layout.fillWidth: true
                    text: modelData.name
                          + (modelData.admin1 ? ", " + modelData.admin1 : "")
                          + (modelData.country ? ", " + modelData.country : "")
                    onClicked: {
                        page.cfg_locationName = modelData.name;
                        page.cfg_latitude = modelData.latitude;
                        page.cfg_longitude = modelData.longitude;
                        page.results = [];
                        searchField.text = "";
                    }
                }
            }
        }

        Item { Kirigami.FormData.isSection: true }

        QQC2.ComboBox {
            id: tempUnit
            Kirigami.FormData.label: i18n("Temperature:")
            model: [i18n("Celsius (°C)"), i18n("Fahrenheit (°F)")]
        }
        QQC2.ComboBox {
            id: windUnit
            Kirigami.FormData.label: i18n("Wind speed:")
            model: [i18n("km/h"), i18n("mph"), i18n("m/s")]
        }
        QQC2.ComboBox {
            id: pressureUnit
            Kirigami.FormData.label: i18n("Pressure:")
            model: [i18n("Millibars (mb)"), i18n("Inches of mercury (in)")]
        }
        QQC2.SpinBox {
            id: refresh
            Kirigami.FormData.label: i18n("Update every:")
            from: 5
            to: 180
            stepSize: 5
            textFromValue: function (v) { return i18np("%1 minute", "%1 minutes", v); }
            valueFromText: function (t) { return parseInt(t); }
        }

        Item { Kirigami.FormData.isSection: true }

        QQC2.ComboBox {
            id: panelStyle
            Kirigami.FormData.label: i18n("In the panel show:")
            model: [i18n("Icon, temperature and condition"), i18n("Icon and temperature")]
        }
        QQC2.ComboBox {
            id: boardTheme
            Kirigami.FormData.label: i18n("Board theme:")
            model: [i18n("Follow Plasma colours"), i18n("Light"), i18n("Dark")]
        }
        RowLayout {
            Kirigami.FormData.label: i18n("Acrylic tint:")
            QQC2.Slider {
                id: acrylic
                from: 0
                to: 100
                stepSize: 1
                Layout.preferredWidth: Kirigami.Units.gridUnit * 12
            }
            QQC2.Label { text: Math.round(acrylic.value) + "%" }
        }
        QQC2.Label {
            Layout.preferredWidth: Kirigami.Units.gridUnit * 22
            wrapMode: Text.WordWrap
            font: Kirigami.Theme.smallFont
            opacity: 0.75
            text: i18n("Lower values let more of the blurred desktop show through. The blur itself is drawn by KWin: keep the Blur desktop effect on and use a Plasma style with translucent popups.")
        }
        QQC2.CheckBox {
            id: boardHeader
            Kirigami.FormData.label: i18n("Board:")
            text: i18n("Show the clock at the top, like the Windows Widgets board")
        }
        QQC2.ComboBox {
            id: defaultTab
            Kirigami.FormData.label: i18n("Forecast opens on:")
            model: [i18n("Hourly"), i18n("Daily")]
        }
    }
}
