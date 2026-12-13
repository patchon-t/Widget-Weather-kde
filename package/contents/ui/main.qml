import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    readonly property var cfg: Plasmoid.configuration
    readonly property alias weather: weatherModel
    readonly property bool vertical: Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property bool inPanel: Plasmoid.location === PlasmaCore.Types.TopEdge
                                    || Plasmoid.location === PlasmaCore.Types.BottomEdge
                                    || Plasmoid.location === PlasmaCore.Types.LeftEdge
                                    || Plasmoid.location === PlasmaCore.Types.RightEdge

    // Light or dark "Windows" look for the panel button and the board.
    readonly property bool systemDark: {
        var c = Kirigami.Theme.backgroundColor;
        return (0.299 * c.r + 0.587 * c.g + 0.114 * c.b) < 0.5;
    }
    readonly property bool dark: cfg.boardTheme === 2 || (cfg.boardTheme === 0 && systemDark)

    // Segoe UI Variable when it is installed, otherwise the Plasma font.
    readonly property string fontFamily: {
        var wanted = ["Segoe UI Variable Text", "Segoe UI Variable Display", "Segoe UI Variable", "Segoe UI"];
        var have = Qt.fontFamilies();
        for (var i = 0; i < wanted.length; ++i) {
            if (have.indexOf(wanted[i]) >= 0)
                return wanted[i];
        }
        return Kirigami.Theme.defaultFont.family;
    }
    readonly property string displayFontFamily: {
        var have = Qt.fontFamilies();
        if (have.indexOf("Segoe UI Variable Display") >= 0)
            return "Segoe UI Variable Display";
        return fontFamily;
    }

    function setConfig(key, value) {
        Plasmoid.configuration[key] = value;
    }

    function configure() {
        Plasmoid.internalAction("configure").trigger();
    }

    function openForecast() {
        var q = encodeURIComponent(i18nc("web search query", "weather") + " " + weather.locationName);
        Qt.openUrlExternally("https://www.bing.com/search?q=" + q);
    }

    WeatherModel {
        id: weatherModel
        cfg: root.cfg
    }

    Plasmoid.icon: weather.hasData ? weather.iconSource : "weather-few-clouds"
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    Plasmoid.status: PlasmaCore.Types.ActiveStatus

    toolTipMainText: weather.hasData
                     ? weather.deg(weather.current.temp) + " " + weather.conditionText
                     : i18n("Weather")
    toolTipSubText: weather.hasData
                    ? weather.locationName + "\n"
                      + i18n("High %1  Low %2", weather.deg(weather.current.high), weather.deg(weather.current.low))
                    : (weather.error.length ? weather.error : i18n("Loading…"))

    preferredRepresentation: inPanel ? compactRepresentation : fullRepresentation

    compactRepresentation: CompactRepresentation {
        app: root
    }

    fullRepresentation: FullRepresentation {
        app: root
    }

    Plasmoid.contextualActions: [
        PlasmaCore.Action {
            text: i18n("Refresh")
            icon.name: "view-refresh"
            onTriggered: weatherModel.refresh()
        },
        PlasmaCore.Action {
            text: i18n("Show in °F")
            checkable: true
            checked: root.cfg.temperatureUnit === 1
            onTriggered: root.setConfig("temperatureUnit", checked ? 1 : 0)
        },
        PlasmaCore.Action {
            text: i18n("See full forecast")
            icon.name: "internet-web-browser"
            onTriggered: root.openForecast()
        }
    ]
}
