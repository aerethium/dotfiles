pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import shell.services
import Ryoku.Ui.Singletons
import "../kit" as K
import "../settings" as S
import "../../python" as Py

Item {
    id: root

    required property var scene

    function wxIcon(hex) {
        const m = {"#FFB814":"sun","#E9B44C":"sun","#FFD76E":"moon","#A9B4E8":"moon","#D9B77A":"pcday","#9AA0D0":"pcnight","#8FA3BF":"cloud","#7B85A8":"cloud","#93A9B5":"fog","#7FA7CC":"drizzle","#6F8BC0":"drizzle","#5B8FC9":"rain","#5170B8":"rain","#B7D3E8":"snow","#AEB9E6":"snow","#8D7CC9":"storm","#7763B3":"storm"};
        return Qt.resolvedUrl("../../python/assets/weather/" + (m[String(hex).toUpperCase()] || "cloud") + ".svg");
    }

    readonly property date now: clock.date
    readonly property bool showClock: !S.Prefs.hasModule("clock")
    readonly property bool showWeather: S.Prefs.voiceWeather && Weather.available
        && !S.Prefs.hasModule("weather")
    readonly property var currentWeather: Weather.current

    readonly property bool weatherShown: showWeather
    readonly property real weatherLeft: content.x + weatherRow.x

    implicitWidth: content.implicitWidth
    implicitHeight: K.Style.barH

    function weatherGlyph(code, isDay) {
        const value = Number(code);
        if (value === 0)
            return isDay ? "sunny" : "clear_night";
        if (value === 1 || value === 2)
            return "partly_cloudy_day";
        if (value === 3)
            return "cloud";
        if (value === 45 || value === 48)
            return "foggy";
        if (value >= 51 && value <= 57)
            return "rainy_light";
        if (value >= 51 && value <= 67)
            return "rainy";
        if (value >= 71 && value <= 77)
            return "weather_snowy";
        if (value >= 80 && value <= 82)
            return "rainy";
        if (value >= 95)
            return "thunderstorm";
        return "cloud";
    }

    function weatherColor(code, isDay) {
        const value = Number(code);
        if (value === 0) return isDay ? "#FFD60A" : "#AEB9E8";
        if (value === 1 || value === 2) return "#F2C94C";
        if (value === 3) return "#9AA0A6";
        if (value === 45 || value === 48) return "#A7B1BC";
        if (value >= 51 && value <= 57) return "#7FC8F8";
        if (value >= 61 && value <= 65) return "#3B9CFF";
        if (value === 66 || value === 67) return "#64D2FF";
        if (value >= 71 && value <= 77) return "#E8F4FF";
        if (value >= 80 && value <= 82) return "#0A84FF";
        if (value === 85 || value === 86) return "#DCEBFF";
        if (value >= 95) return "#FFB020";
        return "#9AA0A6";
    }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: K.Style.s2

        Column {
            visible: root.showClock
            anchors.verticalCenter: parent.verticalCenter
            spacing: 0

            K.Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: TimeFormat.format(root.now, S.Prefs.seconds)
                role: "bar"
                numeric: true
                strong: true
            }

            K.Label {
                visible: S.Prefs.showDate
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.now.toLocaleDateString(TimeFormat.locale, "ddd d MMM")
                role: "barSub"
                tone: "dim"
                numeric: true
            }
        }

        Row {
            id: weatherRow
            visible: root.showWeather
            anchors.verticalCenter: parent.verticalCenter
            spacing: K.Style.s1

            // same icon and color as the weather panel
            Image {
                anchors.verticalCenter: parent.verticalCenter
                width: K.Style.barIcon
                height: K.Style.barIcon
                sourceSize: Qt.size(64, 64)
                fillMode: Image.PreserveAspectFit
                source: root.wxIcon(Py.Weather.currentHex)
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: false
                text: Py.Weather.currentIcon
                font.family: Py.ThemeBackend.fontFamily
                font.pixelSize: K.Style.barIcon
                color: Py.Weather.currentHex
            }

            K.Glyph {
                visible: false
                anchors.verticalCenter: parent.verticalCenter
                name: root.weatherGlyph(root.currentWeather ? root.currentWeather.code : -1,
                    root.currentWeather ? root.currentWeather.isDay === true : true)
                size: K.Style.barIcon
                tone: "dim"
                color: root.weatherColor(root.currentWeather ? root.currentWeather.code : -1,
                    root.currentWeather ? root.currentWeather.isDay === true : true)
            }

            K.Label {
                anchors.verticalCenter: parent.verticalCenter
                text: Py.Weather.currentTemp !== "" ? (Math.round(Number(Py.Weather.currentTemp)) + Py.Weather.unitSym) : Weather.temp
                role: "bar"
                numeric: true
            }
        }
    }

    SystemClock {
        id: clock
        precision: S.Prefs.seconds ? SystemClock.Seconds : SystemClock.Minutes
    }
}
