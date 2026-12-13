/*
 * Weather data for the widget.
 *
 * Data: Open-Meteo (https://open-meteo.com), free and without an API key.
 * Automatic location: ipapi.co, with ip-api.com as fallback.
 */
import QtQuick

Item {
    id: model
    visible: false

    // The applet configuration (Plasmoid.configuration or a stand-in object).
    property var cfg

    // ---- state ---------------------------------------------------------
    property bool loading: false
    property string error: ""
    property bool hasData: false
    property date lastUpdated

    property string locationName: ""
    property real latitude: 0
    property real longitude: 0

    // Current conditions.
    property var current: ({
        temp: 0, feels: 0, code: 0, isDay: true, humidity: 0,
        wind: 0, windDir: 0, gust: 0, pressure: 0, visibility: -1,
        uv: -1, aqi: -1, high: 0, low: 0, pop: 0, dewPoint: 0
    })
    // [{ label, time, code, isDay, temp, pop }]
    property var hourly: []
    // [{ label, date, code, high, low, pop }]
    property var daily: []

    readonly property bool fahrenheit: cfg ? cfg.temperatureUnit === 1 : false
    readonly property string tempUnit: fahrenheit ? "°F" : "°C"
    readonly property string conditionText: textFor(current.code, current.isDay)
    readonly property string iconName: iconFor(current.code, current.isDay)
    readonly property string iconSource: imageFor(current.code, current.isDay)

    // ---- weather code → Windows wording and Fluent 3D icon -------------
    // WMO weather interpretation codes, as returned by Open-Meteo.
    function iconFor(code, isDay) {
        switch (code) {
        case 0: return isDay ? "sun" : "crescent_moon";
        case 1: return isDay ? "sun_behind_small_cloud" : "moon_behind_small_cloud";
        case 2: return isDay ? "sun_behind_cloud" : "moon_behind_cloud";
        case 3: return "cloud";
        case 45: case 48: return "fog";
        case 51: case 53: case 80: case 81:
            return isDay ? "sun_behind_rain_cloud" : "cloud_with_rain";
        case 55: case 56: case 57: case 61: case 63: case 65:
        case 66: case 67: case 82:
            return "cloud_with_rain";
        case 71: case 73: case 75: case 77: case 85: case 86:
            return "cloud_with_snow";
        case 95: case 96: case 99:
            return "cloud_with_lightning_and_rain";
        default: return isDay ? "sun_behind_cloud" : "moon_behind_cloud";
        }
    }

    function imageFor(code, isDay) {
        return Qt.resolvedUrl("../images/weather/" + iconFor(code, isDay) + ".png");
    }

    function textFor(code, isDay) {
        switch (code) {
        case 0: return isDay ? i18nc("weather condition", "Sunny") : i18nc("weather condition", "Clear");
        case 1: return isDay ? i18nc("weather condition", "Mostly sunny") : i18nc("weather condition", "Mostly clear");
        case 2: return isDay ? i18nc("weather condition", "Partly sunny") : i18nc("weather condition", "Partly cloudy");
        case 3: return i18nc("weather condition", "Cloudy");
        case 45: return i18nc("weather condition", "Fog");
        case 48: return i18nc("weather condition", "Freezing fog");
        case 51: return i18nc("weather condition", "Light drizzle");
        case 53: return i18nc("weather condition", "Drizzle");
        case 55: return i18nc("weather condition", "Heavy drizzle");
        case 56: case 57: return i18nc("weather condition", "Freezing drizzle");
        case 61: return i18nc("weather condition", "Light rain");
        case 63: return i18nc("weather condition", "Rain");
        case 65: return i18nc("weather condition", "Heavy rain");
        case 66: case 67: return i18nc("weather condition", "Freezing rain");
        case 71: return i18nc("weather condition", "Light snow");
        case 73: return i18nc("weather condition", "Snow");
        case 75: return i18nc("weather condition", "Heavy snow");
        case 77: return i18nc("weather condition", "Snow grains");
        case 80: return i18nc("weather condition", "Light rain showers");
        case 81: return i18nc("weather condition", "Rain showers");
        case 82: return i18nc("weather condition", "Heavy rain showers");
        case 85: case 86: return i18nc("weather condition", "Snow showers");
        case 95: return i18nc("weather condition", "Thunderstorms");
        case 96: case 99: return i18nc("weather condition", "Thunderstorms with hail");
        default: return i18nc("weather condition", "Mostly cloudy");
        }
    }

    function isRain(code) {
        return (code >= 51 && code <= 67) || (code >= 80 && code <= 82) || code >= 95;
    }

    function uvText(uv) {
        if (uv < 0) return "";
        if (uv < 3) return i18nc("UV index level", "Low");
        if (uv < 6) return i18nc("UV index level", "Moderate");
        if (uv < 8) return i18nc("UV index level", "High");
        if (uv < 11) return i18nc("UV index level", "Very high");
        return i18nc("UV index level", "Extreme");
    }

    function aqiText(aqi) {
        if (aqi < 0) return "";
        if (aqi <= 50) return i18nc("air quality", "Good");
        if (aqi <= 100) return i18nc("air quality", "Moderate");
        if (aqi <= 150) return i18nc("air quality", "Unhealthy for sensitive groups");
        if (aqi <= 200) return i18nc("air quality", "Unhealthy");
        if (aqi <= 300) return i18nc("air quality", "Very unhealthy");
        return i18nc("air quality", "Hazardous");
    }

    function aqiColor(aqi) {
        if (aqi <= 50) return "#3FB950";
        if (aqi <= 100) return "#E3C341";
        if (aqi <= 150) return "#F08A24";
        if (aqi <= 200) return "#E5484D";
        if (aqi <= 300) return "#A855C7";
        return "#8B2D3A";
    }

    // ---- formatting -----------------------------------------------------
    function deg(v) {
        return Math.round(v) + "°";
    }

    function windText(v) {
        var u = cfg ? cfg.windUnit : 0;
        var name = u === 1 ? i18nc("unit", "mph") : (u === 2 ? i18nc("unit", "m/s") : i18nc("unit", "km/h"));
        return Math.round(v) + " " + name;
    }

    function windDirText(d) {
        var names = [i18nc("compass", "N"), i18nc("compass", "NE"), i18nc("compass", "E"), i18nc("compass", "SE"),
                     i18nc("compass", "S"), i18nc("compass", "SW"), i18nc("compass", "W"), i18nc("compass", "NW")];
        return names[Math.round(((d % 360) + 360) % 360 / 45) % 8];
    }

    function pressureText(hpa) {
        if (cfg && cfg.pressureUnit === 1)
            return (hpa * 0.0295300).toFixed(2) + " " + i18nc("unit", "in");
        return Math.round(hpa) + " " + i18nc("unit", "mb");
    }

    function visibilityText(m) {
        if (m < 0) return "–";
        if (fahrenheit)
            return (m / 1609.344).toFixed(m < 16093 ? 1 : 0).replace(/\.0$/, "") + " " + i18nc("unit", "mi");
        return (m / 1000).toFixed(m < 10000 ? 1 : 0).replace(/\.0$/, "") + " " + i18nc("unit", "km");
    }

    // "2026-12-13T14:00" → local Date with the same wall clock
    function parseLocal(s) {
        var d = new Date(parseInt(s.substr(0, 4)), parseInt(s.substr(5, 2)) - 1, parseInt(s.substr(8, 2)),
                         s.length > 10 ? parseInt(s.substr(11, 2)) : 0,
                         s.length > 13 ? parseInt(s.substr(14, 2)) : 0);
        return d;
    }

    function hourLabel(d) {
        var fmt = Qt.locale().timeFormat(Locale.ShortFormat);
        if (fmt.indexOf("AP") >= 0 || fmt.indexOf("ap") >= 0 || fmt.indexOf("A") >= 0 || fmt.indexOf("a") >= 0)
            return Qt.formatTime(d, "h AP");
        return Qt.formatTime(d, "HH:mm");
    }

    function timeLabel(d) {
        return Qt.formatTime(d, Qt.locale().timeFormat(Locale.ShortFormat));
    }

    readonly property bool summaryRain: summary !== i18n("No rain expected in the next 12 hours")

    // Short sentence under the temperature, like the Windows card.
    readonly property string summary: {
        if (!hasData) return "";
        for (var i = 0; i < Math.min(hourly.length, 12); ++i) {
            var h = hourly[i];
            if (h.pop >= 50 || isRain(h.code)) {
                if (i === 0 && isRain(current.code))
                    return i18n("Rain is expected to continue for the next hour");
                return i18n("Rain likely around %1", hourLabel(h.time));
            }
        }
        if (daily.length > 1 && daily[1].pop >= 50)
            return i18n("Rain likely tomorrow");
        return i18n("No rain expected in the next 12 hours");
    }

    // ---- networking -----------------------------------------------------
    function getJson(url, ok, fail) {
        var xhr = new XMLHttpRequest();
        xhr.onreadystatechange = function () {
            if (xhr.readyState !== XMLHttpRequest.DONE)
                return;
            if (xhr.status === 200) {
                var obj = null;
                try {
                    obj = JSON.parse(xhr.responseText);
                } catch (e) {
                    fail("Invalid response");
                    return;
                }
                ok(obj);
            } else {
                fail(xhr.status > 0 ? ("HTTP " + xhr.status) : i18n("No connection"));
            }
        };
        xhr.open("GET", url);
        xhr.send();
    }

    function refresh() {
        if (!cfg) return;
        loading = true;
        error = "";
        if (cfg.autoLocation) {
            locateByIp(function (lat, lon, name) {
                latitude = lat; longitude = lon;
                locationName = name || i18n("Current location");
                fetchWeather();
            }, function () {
                useConfiguredLocation();
            });
        } else {
            useConfiguredLocation();
        }
    }

    function useConfiguredLocation() {
        latitude = cfg.latitude;
        longitude = cfg.longitude;
        locationName = cfg.locationName && cfg.locationName.length ? cfg.locationName : i18n("Bangkok");
        fetchWeather();
    }

    function locateByIp(ok, fail) {
        getJson("https://ipapi.co/json/", function (j) {
            if (j && j.latitude !== undefined && !j.error) {
                ok(j.latitude, j.longitude, j.city || j.region || "");
            } else {
                fallback();
            }
        }, fallback);
        function fallback() {
            getJson("http://ip-api.com/json/?fields=status,city,regionName,lat,lon", function (j) {
                if (j && j.status === "success")
                    ok(j.lat, j.lon, j.city || j.regionName || "");
                else
                    fail();
            }, fail);
        }
    }

    function fetchWeather() {
        var wind = ["kmh", "mph", "ms"][cfg.windUnit] || "kmh";
        var url = "https://api.open-meteo.com/v1/forecast"
                + "?latitude=" + latitude.toFixed(4)
                + "&longitude=" + longitude.toFixed(4)
                + "&current=temperature_2m,relative_humidity_2m,apparent_temperature,is_day,weather_code,"
                + "pressure_msl,wind_speed_10m,wind_direction_10m,wind_gusts_10m,dew_point_2m"
                + "&hourly=temperature_2m,weather_code,precipitation_probability,is_day,visibility,uv_index"
                + "&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max,sunrise,sunset,uv_index_max"
                + "&timezone=auto&forecast_days=10"
                + "&temperature_unit=" + (fahrenheit ? "fahrenheit" : "celsius")
                + "&wind_speed_unit=" + wind;
        getJson(url, function (j) {
            parse(j);
            fetchAirQuality();
        }, function (msg) {
            loading = false;
            error = msg;
        });
    }

    function fetchAirQuality() {
        var url = "https://air-quality-api.open-meteo.com/v1/air-quality"
                + "?latitude=" + latitude.toFixed(4)
                + "&longitude=" + longitude.toFixed(4)
                + "&current=us_aqi&timezone=auto";
        getJson(url, function (j) {
            var c = Object.assign({}, current);
            c.aqi = (j.current && j.current.us_aqi !== null && j.current.us_aqi !== undefined) ? j.current.us_aqi : -1;
            current = c;
            loading = false;
        }, function () {
            loading = false;
        });
    }

    function parse(j) {
        var cur = j.current, H = j.hourly, D = j.daily;
        var nowKey = cur.time.substr(0, 13) + ":00";
        var start = 0;
        for (var i = 0; i < H.time.length; ++i) {
            if (H.time[i] >= nowKey) { start = i; break; }
        }

        var c = {
            temp: cur.temperature_2m,
            feels: cur.apparent_temperature,
            code: cur.weather_code,
            isDay: cur.is_day === 1,
            humidity: cur.relative_humidity_2m,
            wind: cur.wind_speed_10m,
            windDir: cur.wind_direction_10m,
            gust: cur.wind_gusts_10m,
            pressure: cur.pressure_msl,
            dewPoint: cur.dew_point_2m,
            visibility: H.visibility ? (H.visibility[start] !== null ? H.visibility[start] : -1) : -1,
            uv: H.uv_index ? (H.uv_index[start] !== null ? H.uv_index[start] : -1) : -1,
            aqi: current.aqi,
            high: D.temperature_2m_max[0],
            low: D.temperature_2m_min[0],
            pop: D.precipitation_probability_max[0] || 0,
            sunrise: D.sunrise ? parseLocal(D.sunrise[0]) : null,
            sunset: D.sunset ? parseLocal(D.sunset[0]) : null
        };

        var hrs = [];
        for (var k = start + 1; k < Math.min(H.time.length, start + 25); ++k) {
            var t = parseLocal(H.time[k]);
            hrs.push({
                label: hourLabel(t),
                time: t,
                code: H.weather_code[k],
                isDay: H.is_day[k] === 1,
                temp: H.temperature_2m[k],
                pop: H.precipitation_probability[k] || 0
            });
        }

        var days = [];
        for (var d = 0; d < D.time.length; ++d) {
            var dt = parseLocal(D.time[d]);
            days.push({
                label: d === 0 ? i18nc("forecast day", "Today")
                               : Qt.locale().dayName(dt.getDay(), Locale.ShortFormat),
                date: dt,
                code: D.weather_code[d],
                high: D.temperature_2m_max[d],
                low: D.temperature_2m_min[d],
                pop: D.precipitation_probability_max[d] || 0
            });
        }

        current = c;
        hourly = hrs;
        daily = days;
        hasData = true;
        lastUpdated = new Date();
    }

    Timer {
        id: refreshTimer
        interval: Math.max(5, model.cfg ? model.cfg.refreshMinutes : 15) * 60 * 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: model.refresh()
    }

    // Re-fetch shortly after any setting that changes the request.
    Timer {
        id: debounce
        interval: 400
        onTriggered: model.refresh()
    }
    Connections {
        target: model.cfg
        ignoreUnknownSignals: true
        function onAutoLocationChanged() { debounce.restart(); }
        function onLatitudeChanged() { debounce.restart(); }
        function onLongitudeChanged() { debounce.restart(); }
        function onLocationNameChanged() { debounce.restart(); }
        function onTemperatureUnitChanged() { debounce.restart(); }
        function onWindUnitChanged() { debounce.restart(); }
    }
}
