import QtQuick
import Qt5Compat.GraphicalEffects
import shell.services
import shell.barkit as Pill
import "../kit" as K
import "../../python" as Py

Item {
    id: root

    required property var scene
    required property string lane
    property bool present: Weather.available

    readonly property var current: Weather.current
    readonly property string place: Weather.location.length > 0
        ? Weather.location : Weather.city
    readonly property string hintText: Weather.condition.length > 0
        && place.length > 0 ? Weather.condition + ", " + place
        : Weather.condition.length > 0 ? Weather.condition : place

    implicitWidth: present ? content.implicitWidth + 2 * K.Style.hitPad : 0
    implicitHeight: K.Style.barH
    height: K.Style.barH

    function fallbackSymbol(code, day) {
        const phase = day ? "day" : "night";
        if (code === 0) return "weather-clear-" + phase;
        if (code === 1 || code === 2) return "weather-partly-cloudy-" + phase;
        if (code === 3) return "weather-overcast";
        if (code >= 51 && code <= 57) return "weather-drizzle";
        if (code >= 95) return "weather-thunderstorm";
        return "weather-cloudy";
    }

    function symbolName() {
        const icon = String(current && current.icon ? current.icon : "");
        if (icon.length > 0)
            return icon.indexOf("wx-") === 0 ? "weather-" + icon.slice(3) : icon;
        return fallbackSymbol(Number(current ? current.code : -1),
            current ? current.isDay === true : true);
    }

    function wxStops(hex) {
        switch (String(hex).toUpperCase()) {
        case "#E9B44C": return ["#FFD98A", "#FFB547", "#FF9A2E", "#F2741F"];
        case "#A9B4E8": return ["#F1F3FA", "#D3D8EA", "#B4BCD8", "#939CC0"];
        case "#D9B77A": return ["#FFB547", "#FF9A2E", "#E3E9F1", "#AEBDD0"];
        case "#9AA0D0": return ["#E6DDB8", "#C9CBE0", "#B7C0D8", "#8792B4"];
        case "#7B85A8": return ["#D5DAE6", "#B3BBCD", "#929BB2", "#737D97"];
        case "#93A9B5": return ["#E3E9EC", "#C3CED4", "#A2B1BA", "#81929D"];
        case "#7FA7CC": case "#6F8BC0": case "#5B8FC9": case "#5170B8":
            return ["#EDF2F8", "#C3D2E4", "#6E9FD4", "#3F74B5"];
        case "#B7D3E8": case "#AEB9E6": return ["#FFFFFF", "#EAF1F8", "#C8DAEA", "#A2BDD6"];
        case "#8D7CC9": case "#7763B3": return ["#C7CCE0", "#949CC0", "#E2C260", "#C99A35"];
        }
        return ["#F4F7FA", "#D6DEE8", "#B4C0CF", "#93A2B5"];
    }

    function wxIcon(hex) {
        const m = {"#FFB814":"sun","#E9B44C":"sun","#FFD76E":"moon","#A9B4E8":"moon","#D9B77A":"pcday","#9AA0D0":"pcnight","#8FA3BF":"cloud","#7B85A8":"cloud","#93A9B5":"fog","#7FA7CC":"rain","#6F8BC0":"rain","#5B8FC9":"rain","#5170B8":"rain","#B7D3E8":"snow","#AEB9E6":"snow","#8D7CC9":"storm","#7763B3":"storm"};
        return Qt.resolvedUrl("../../python/assets/weather/" + (m[String(hex).toUpperCase()] || "cloud") + ".svg");
    }

    function weatherColor() {
        const code = Number(current ? current.code : -1);
        const day = current ? current.isDay === true : true;
        const pick = (d, n) => day ? d : n;
        if (code === 0) return pick("#E9B44C", "#A9B4E8");
        if (code === 1 || code === 2) return pick("#D9B77A", "#9AA0D0");
        if (code === 45 || code === 48) return "#93A9B5";
        if (code >= 51 && code <= 57) return pick("#7FA7CC", "#6F8BC0");
        if ((code >= 71 && code <= 77) || code === 85 || code === 86) return pick("#B7D3E8", "#AEB9E6");
        if (code >= 95) return pick("#8D7CC9", "#7763B3");
        if (code >= 61) return pick("#5B8FC9", "#5170B8");
        return pick("#8FA3BF", "#7B85A8");
    }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: K.Style.s1
        scale: press.pressScale

        Image {
            anchors.verticalCenter: parent.verticalCenter
            width: K.Style.barIcon
            height: K.Style.barIcon
            sourceSize: Qt.size(64, 64)
            fillMode: Image.PreserveAspectFit
            source: root.wxIcon((Py.Weather.data && Py.Weather.data.current_hex) || root.weatherColor())
        }

        Text {
            visible: false
            anchors.verticalCenter: parent.verticalCenter
            text: Py.Weather.currentIcon
            font.family: Py.ThemeBackend.fontFamily
            font.pixelSize: K.Style.barIcon
            color: "white"
            layer.enabled: true
            layer.effect: LinearGradient {
                id: nowFill
                readonly property var stops: root.wxStops((Py.Weather.data && Py.Weather.data.current_hex) || "")
                start: Qt.point(width * 0.2, 0)
                end: Qt.point(width * 0.8, height)
                gradient: Gradient {
                    GradientStop { position: 0.15; color: nowFill.stops[0] }
                    GradientStop { position: 0.42; color: nowFill.stops[1] }
                    GradientStop { position: 0.62; color: nowFill.stops[2] }
                    GradientStop { position: 0.88; color: nowFill.stops[3] }
                }
            }
        }

        Pill.SymbolIcon {
            visible: false
            anchors.verticalCenter: parent.verticalCenter
            width: K.Style.barIcon
            height: K.Style.barIcon
            name: root.symbolName()
            size: K.Style.barIcon
            color: root.weatherColor()
            layer.enabled: true
            layer.effect: LinearGradient {
                start: Qt.point(width * 0.2, 0)
                end: Qt.point(width * 0.8, height)
                gradient: Gradient {
                    GradientStop { position: 0.15; color: root.wxStops(root.weatherColor())[0] }
                    GradientStop { position: 0.42; color: root.wxStops(root.weatherColor())[1] }
                    GradientStop { position: 0.62; color: root.wxStops(root.weatherColor())[2] }
                    GradientStop { position: 0.88; color: root.wxStops(root.weatherColor())[3] }
                }
            }
        }

        K.Label {
            anchors.verticalCenter: parent.verticalCenter
            text: Weather.temp
            role: "bar"
            numeric: true
            strong: true
        }
    }

    K.Press {
        id: press
        radius: K.Style.radius
        onClicked: root.scene.toggleCard("weather", root)
        onRightClicked: root.scene.toggleCard("weather", root)
        onHoveredChanged: root.scene.hoverCard("weather", root, hovered)
    }

    K.Hint {
        target: root
        text: root.hintText
        shown: root.present && press.hovered && root.hintText.length > 0
    }
}
