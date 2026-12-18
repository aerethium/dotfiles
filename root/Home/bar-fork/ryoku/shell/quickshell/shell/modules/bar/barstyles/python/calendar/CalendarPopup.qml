import QtQuick
import Qt5Compat.GraphicalEffects
import QtQuick.Layouts
import QtQuick.Controls
import QtCore
import Quickshell
import Quickshell.Io
import QtQuick.Window
import "../"
import "../reusables"

Item {
    id: window
    visible: false
    focus: true

    function s(val) {
        return Scaler.s(val * 1.1);
    }

    property real targetMasterHeight: window.s(510)
    property string viewMode: ""
    property real targetMasterWidth: window.s(viewMode === "calendar" ? 390
        : viewMode === "weather" ? 1010 : 1360)
    implicitWidth: targetMasterWidth
    implicitHeight: targetMasterHeight
    width: targetMasterWidth
    height: targetMasterHeight

    Timer {
        id: focusTimer
        interval: 50
        repeat: false
        onTriggered: window.forceActiveFocus()
    }

    Shortcut {
        sequence: "Left"
        enabled: window.visible
        onActivated: {
            if (calHover.hovered) {
                window.setMonthOffset(window.targetMonthOffset - 1);
            } else {
                window.setWeatherView(window.targetWeatherView - 1);
            }
        }
    }

    Shortcut {
        sequence: "Right"
        enabled: window.visible
        onActivated: {
            if (calHover.hovered) {
                window.setMonthOffset(window.targetMonthOffset + 1);
            } else {
                window.setWeatherView(window.targetWeatherView + 1);
            }
        }
    }

    readonly property color base: ThemeBackend.base
    readonly property color mantle: ThemeBackend.mantle
    readonly property color crust: ThemeBackend.crust
    readonly property color text: ThemeBackend.text
    readonly property color subtext1: ThemeBackend.subtext1
    readonly property color subtext0: ThemeBackend.subtext0
    readonly property color overlay2: ThemeBackend.overlay2
    readonly property color overlay1: ThemeBackend.overlay1
    readonly property color overlay0: ThemeBackend.overlay0
    readonly property color surface2: ThemeBackend.surface2
    readonly property color surface1: ThemeBackend.surface1
    readonly property color surface0: ThemeBackend.surface0

    readonly property color mauve: ThemeBackend.mauve
    readonly property color pink: ThemeBackend.pink
    readonly property color blue: ThemeBackend.blue
    readonly property color sapphire: ThemeBackend.sapphire
    readonly property color peach: ThemeBackend.peach
    readonly property color yellow: ThemeBackend.yellow
    readonly property color teal: ThemeBackend.teal
    readonly property color green: ThemeBackend.green
    readonly property color red: ThemeBackend.red

    readonly property string scriptsDir: Caching.payloadDir + "/calendar"

    readonly property color timeColor: {
        let h = window.currentTime.getHours();
        if (h >= 5 && h < 12) return window.peach;
        if (h >= 12 && h < 17) return window.sapphire;
        if (h >= 17 && h < 21) return window.mauve;
        return window.blue;
    }

    readonly property color timeAccent: {
        let h = window.currentTime.getHours();
        if (h >= 5 && h < 12) return window.yellow;
        if (h >= 12 && h < 17) return window.teal;
        if (h >= 17 && h < 21) return window.pink;
        return window.mauve;
    }

    readonly property color textAccent: Qt.tint(window.timeAccent, Qt.alpha(window.text, 0.35))

    property bool startupComplete: false
    property real introMain: 0
    property real introAmbient: 0
    property real introClock: 0
    property real introCalendar: 0
    property real introWeather: 0

    property var exitCallback: null

    function startExit(onFinished) {
        introAnim.stop();
        exitCallback = onFinished;
        exitAnim.restart();
    }

    function resetAndPlayIntro() {
        exitAnim.stop();
        startupComplete = false;
        introMain = 0;
        introAmbient = 0;
        introClock = 0;
        introCalendar = 0;
        introWeather = 0;
        transitionSpin = 0.0;
        transitionScale = 1.0;
        weatherContentOpacity = 1.0;
        weatherContentOffset = 0.0;
        calendarContentOpacity = 1.0;
        calendarContentOffset = 0.0;
        introAnim.restart();
    }

    onVisibleChanged: {
        if (visible) {
            forceActiveFocus();
            focusTimer.restart();
            window.gridDay = DateTime.now.getDate();
            updateCalendarGrid();
            Weather.refreshIfOld(120000);
            resetAndPlayIntro();
        } else {
            introAnim.stop();
            exitAnim.stop();
            weatherTransitionAnim.stop();
            calendarTransitionAnim.stop();
            startupComplete = false;
            introMain = 0;
            introAmbient = 0;
            introClock = 0;
            introCalendar = 0;
            introWeather = 0;
            transitionSpin = 0.0;
            transitionScale = 1.0;
            weatherContentOpacity = 1.0;
            weatherContentOffset = 0.0;
            calendarContentOpacity = 1.0;
            calendarContentOffset = 0.0;
        }
    }

    SequentialAnimation {
        id: introAnim
        running: false

        PauseAnimation { duration: 20 }

        ParallelAnimation {
            NumberAnimation { target: window; property: "introMain"; from: 0; to: 1.0; duration: 800; easing.type: Easing.OutQuart }

            SequentialAnimation {
                PauseAnimation { duration: 150 }
                NumberAnimation { target: window; property: "introAmbient"; from: 0; to: 1.0; duration: 1000; easing.type: Easing.OutSine }
            }

            SequentialAnimation {
                PauseAnimation { duration: 250 }
                NumberAnimation { target: window; property: "introClock"; from: 0; to: 1.0; duration: 900; easing.type: Easing.OutBack; easing.overshoot: 1.15 }
            }

            SequentialAnimation {
                PauseAnimation { duration: 400 }
                NumberAnimation { target: window; property: "introCalendar"; from: 0; to: 1.0; duration: 850; easing.type: Easing.OutQuint }
            }

            SequentialAnimation {
                PauseAnimation { duration: 400 }
                NumberAnimation { target: window; property: "introWeather"; from: 0; to: 1.0; duration: 850; easing.type: Easing.OutQuint }
            }
        }
        ScriptAction { script: window.startupComplete = true }
    }

    SequentialAnimation {
        id: exitAnim
        running: false
        ParallelAnimation {
            NumberAnimation { target: window; property: "introWeather"; to: 0; duration: 150; easing.type: Easing.InCubic }
            NumberAnimation { target: window; property: "introCalendar"; to: 0; duration: 150; easing.type: Easing.InCubic }
            SequentialAnimation {
                PauseAnimation { duration: 30 }
                NumberAnimation { target: window; property: "introClock"; to: 0; duration: 160; easing.type: Easing.InBack }
                NumberAnimation { target: window; property: "introAmbient"; to: 0; duration: 150; easing.type: Easing.InQuad }
            }
            SequentialAnimation {
                PauseAnimation { duration: 50 }
                NumberAnimation { target: window; property: "introMain"; to: 0; duration: 150; easing.type: Easing.InQuart }
            }
        }
        ScriptAction {
            script: {
                if (window.exitCallback) {
                    let cb = window.exitCallback;
                    window.exitCallback = null;
                    cb();
                }
            }
        }
    }

    property real globalOrbitOffset: 0
    NumberAnimation on globalOrbitOffset {
        from: 0; to: -360; duration: 60000; loops: Animation.Infinite; running: window.visible
    }

    property real globalOscPhase: 0
    NumberAnimation on globalOscPhase {
        from: 0; to: Math.PI * 2; duration: 9000; loops: Animation.Infinite; running: window.visible
    }

    property var currentTime: DateTime.now
    property real currentEpoch: currentTime.getTime() / 1000

    property real secondPulse: 1.0
    NumberAnimation on secondPulse {
        id: pulseReset
        to: 1.0; duration: 600; easing.type: Easing.OutQuint; running: false
    }

    property int gridDay: -1

    Connections {
        target: DateTime
        enabled: window.visible
        function onNowChanged() {
            window.secondPulse = 1.02;
            pulseReset.start();

            let day = DateTime.now.getDate();
            if (day !== window.gridDay) {
                window.gridDay = day;
                window.updateCalendarGrid();
            }
        }
    }

    property var weatherData: {
        const d = Weather.data;
        if (!d || !d.forecast || !d.forecast.length) return d;
        return Object.assign({}, d, { forecast: [d.yesterday || d.forecast[1]].concat(d.forecast) });
    }
    property int weatherView: 1
    function wxIcon(hex) {
        const m = {"#FFB814":"sun","#E9B44C":"sun","#FFD76E":"moon","#D9B77A":"pcday","#9AA0D0":"pcnight","#8FA3BF":"cloud","#7B85A8":"cloud","#93A9B5":"fog","#7FA7CC":"drizzle","#6F8BC0":"drizzle","#5B8FC9":"drizzle","#5170B8":"drizzle","#B7D3E8":"snow","#AEB9E6":"snow","#8D7CC9":"storm","#7763B3":"storm"};
        return Qt.resolvedUrl("../assets/weather/" + (m[String(hex).toUpperCase()] || "cloud") + ".svg");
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

    property color activeWeatherHex: {
        if (!window.weatherData) return window.mauve;
        if (window.weatherView === 1 && window.weatherData.current_hex) return window.weatherData.current_hex;
        if (window.weatherData.forecast && window.weatherData.forecast[window.weatherView]) return window.weatherData.forecast[window.weatherView].hex;
        return window.mauve;
    }

    property int targetWeatherView: 1
    property real weatherContentOpacity: 1.0
    property real weatherContentOffset: 0.0
    property int weatherAnimDirection: 1

    property real transitionSpin: 0.0
    property real transitionScale: 1.0

    property real targetTemp: {
        if (!window.weatherData || window.weatherData.offline) return 0;
        if (window.targetWeatherView === 1 && window.weatherData.current_temp !== undefined) {
            return Number(window.weatherData.current_temp);
        }
        if (window.weatherData.forecast && window.weatherData.forecast[window.targetWeatherView]) {
            return Number(window.weatherData.forecast[window.targetWeatherView].max);
        }
        return 0;
    }

    property real displayedTemp: targetTemp

    Behavior on displayedTemp {
        NumberAnimation {
            id: tempAnim
            duration: 800
            easing.type: Easing.OutQuart
        }
    }

    property bool isTempAnimating: tempAnim.running
    property color tempGlowColor: {
        if (!isTempAnimating || !window.startupComplete) return window.text;
        if (window.targetTemp > window.displayedTemp) return window.red;
        if (window.targetTemp < window.displayedTemp) return window.blue;
        return window.text;
    }

    SequentialAnimation {
        id: weatherTransitionAnim
        ParallelAnimation {
            NumberAnimation { target: window; property: "weatherContentOpacity"; to: 0.0; duration: 250; easing.type: Easing.InSine }
            NumberAnimation { target: window; property: "weatherContentOffset"; to: -window.s(40) * weatherAnimDirection; duration: 250; easing.type: Easing.InSine }
            NumberAnimation { target: window; property: "transitionSpin"; to: 180 * weatherAnimDirection; duration: 250; easing.type: Easing.InBack }
            NumberAnimation { target: window; property: "transitionScale"; to: 0.8; duration: 250; easing.type: Easing.InCubic }
        }
        ScriptAction {
            script: {
                window.weatherView = window.targetWeatherView;
                window.weatherContentOffset = window.s(40) * weatherAnimDirection;
                window.transitionSpin = -180 * weatherAnimDirection;
            }
        }
        ParallelAnimation {
            NumberAnimation { target: window; property: "weatherContentOpacity"; to: 1.0; duration: 400; easing.type: Easing.OutQuart }
            NumberAnimation { target: window; property: "weatherContentOffset"; to: 0.0; duration: 400; easing.type: Easing.OutQuart }
            NumberAnimation { target: window; property: "transitionSpin"; to: 0.0; duration: 600; easing.type: Easing.OutBack; easing.overshoot: 1.2 }
            NumberAnimation { target: window; property: "transitionScale"; to: 1.0; duration: 500; easing.type: Easing.OutBack }
        }
    }

    function setWeatherView(idx) {
        if (idx < 0 || idx > 5 || !window.weatherData) return;
        if (idx === window.targetWeatherView) return;

        if (weatherTransitionAnim.running) {
            weatherTransitionAnim.stop();
            window.weatherView = window.targetWeatherView;
            window.transitionSpin = 0.0;
            window.transitionScale = 1.0;
            window.weatherContentOpacity = 1.0;
            window.weatherContentOffset = 0.0;
        }

        window.weatherAnimDirection = idx > window.weatherView ? 1 : -1;
        window.targetWeatherView = idx;
        weatherTransitionAnim.start();
    }

    function to12h(s) {
        if (!s) return "";
        let parts = String(s).trim().split(" ");
        let clock = parts.length > 1 && parts[0].includes("-") ? parts[1] : parts[0];
        let m = clock.match(/^(\d{1,2}):(\d{2})/);
        if (!m) return String(s);
        let h = parseInt(m[1]);
        let ap = h >= 12 ? "PM" : "AM";
        h = h % 12; if (h === 0) h = 12;
        return h + (m[2] === "00" ? "" : ":" + m[2]) + " " + ap;
    }

    property real hourDrag: 0
    property real ringLast: 0
    property int hourHome: window.weatherView === 1 ? Math.max(0, window.activeHourIndex) : Math.min(12, Math.max(0, window.hourSlots(window.weatherView).length - 1))
    function hourSlots(v) {
        const d = window.weatherData && window.weatherData.forecast ? window.weatherData.forecast[v] : null;
        return d ? (d.timeline || d.hourly || []) : [];
    }
    function ringAngle(p) {
        return Math.atan2(p.y / window.s(window.viewMode === "weather" ? 180 : 124), p.x / window.s(window.viewMode === "weather" ? 290 : 268)) * 180 / Math.PI;
    }
    function ringPress(p) { hourSpring.stop(); window.ringLast = window.ringAngle(p); }
    function ringMove(p) {
        const a = window.ringAngle(p);
        let d = a - window.ringLast;
        if (d > 180) d -= 360;
        if (d < -180) d += 360;
        window.ringLast = a;
        const max = window.hourSlots(window.weatherView).length - 1 - window.hourHome;
        window.hourDrag = Math.max(-window.hourHome, Math.min(max, window.hourDrag + d / 30));
    }
    function ringRelease() { hourSpring.restart(); }
    NumberAnimation { id: hourSpring; target: window; property: "hourDrag"; to: 0; duration: 550; easing.type: Easing.OutCubic }

    property int activeHourIndex: {
        if (window.weatherView !== 1 || !window.weatherData || !window.weatherData.forecast || !window.weatherData.forecast[1] || !window.weatherData.forecast[1].hourly) return -1;

        let ch = window.currentTime.getHours();
        const ct = window.currentTime;
        const pad = n => (n < 10 ? "0" : "") + n;
        const key = ct.getFullYear() + "-" + pad(ct.getMonth() + 1) + "-" + pad(ct.getDate()) + "T" + pad(ct.getHours());
        const ci = window.hourSlots(1).findIndex(t => String(t.time_raw || "").slice(0, 13) === key);
        return Math.max(0, ci >= 0 ? ci : window.hourSlots(1).findIndex(t => t.now));
        let hrArr = [];
        let bestIdx = -1;
        let minDiff = 999;

        for (let i = 0; i < hrArr.length; i++) {
            let timeStr = hrArr[i].time || "00:00";
            let parts = timeStr.trim().split(" ");
            let clockPart = parts.length > 1 && parts[0].includes("-") ? parts[1] : parts[0];
            let h = parseInt(clockPart.split(":")[0]);
            if (isNaN(h)) h = 0;
            let diff = Math.abs(h - ch);
            if (diff < minDiff) {
                minDiff = diff;
                bestIdx = i;
            }
        }
        return bestIdx !== -1 ? bestIdx : 0;
    }

    property real centerOffset: 0
    property int monthOffset: 0
    property int targetMonthOffset: 0
    property string targetMonthName: ""
    ListModel { id: calendarModel }

    property real calendarContentOpacity: 1.0
    property real calendarContentOffset: 0.0
    property int calendarAnimDirection: 1

    SequentialAnimation {
        id: calendarTransitionAnim
        ParallelAnimation {
            NumberAnimation { target: window; property: "calendarContentOpacity"; to: 0.0; duration: 250; easing.type: Easing.InSine }
            NumberAnimation { target: window; property: "calendarContentOffset"; to: -window.s(20) * calendarAnimDirection; duration: 250; easing.type: Easing.InSine }
        }
        ScriptAction {
            script: {
                window.monthOffset = window.targetMonthOffset;
                window.calendarContentOffset = window.s(20) * calendarAnimDirection;
            }
        }
        ParallelAnimation {
            NumberAnimation { target: window; property: "calendarContentOpacity"; to: 1.0; duration: 400; easing.type: Easing.OutQuart }
            NumberAnimation { target: window; property: "calendarContentOffset"; to: 0.0; duration: 400; easing.type: Easing.OutQuart }
        }
    }

    function setMonthOffset(newOffset) {
        if (newOffset === window.targetMonthOffset) return;

        if (calendarTransitionAnim.running) {
            calendarTransitionAnim.stop();
            window.monthOffset = window.targetMonthOffset;
            window.calendarContentOpacity = 1.0;
            window.calendarContentOffset = 0.0;
        }

        window.calendarAnimDirection = newOffset > window.targetMonthOffset ? 1 : -1;
        window.targetMonthOffset = newOffset;
        calendarTransitionAnim.start();
    }

    function updateCalendarGrid() {
        let d = new Date(window.currentTime.getTime());
        d.setDate(1);
        d.setMonth(d.getMonth() + window.monthOffset);

        let targetMonth = d.getMonth();
        let targetYear = d.getFullYear();

        let actualToday = new Date();
        let isRealCurrentMonth = (actualToday.getMonth() === targetMonth && actualToday.getFullYear() === targetYear);
        let todayDate = actualToday.getDate();

        let monthLoc = Qt.locale(I18n.qtLocaleName);
        // standalone month name, so Ukrainian reads "Жовтень 2026" and not "жовтня 2026"
        let monthName = monthLoc.standaloneMonthName(d.getMonth(), Locale.LongFormat);
        window.targetMonthName = monthName.charAt(0).toUpperCase() + monthName.slice(1) + " " + d.getFullYear();

        let firstDay = new Date(targetYear, targetMonth, 1).getDay();
        firstDay = (firstDay === 0) ? 6 : firstDay - 1;

        let daysInMonth = new Date(targetYear, targetMonth + 1, 0).getDate();
        let daysInPrevMonth = new Date(targetYear, targetMonth, 0).getDate();

        calendarModel.clear();

        for (let i = firstDay - 1; i >= 0; i--) {
            calendarModel.append({ dayNum: (daysInPrevMonth - i).toString(), isCurrentMonth: false, isToday: false });
        }
        for (let i = 1; i <= daysInMonth; i++) {
            calendarModel.append({ dayNum: i.toString(), isCurrentMonth: true, isToday: (isRealCurrentMonth && i === todayDate) });
        }
        let remaining = 42 - calendarModel.count;
        for (let i = 1; i <= remaining; i++) {
            calendarModel.append({ dayNum: i.toString(), isCurrentMonth: false, isToday: false });
        }
    }

    onMonthOffsetChanged: updateCalendarGrid()

    Component.onCompleted: {
        updateCalendarGrid();
        if (visible) {
            forceActiveFocus();
            focusTimer.restart();
            Weather.refreshIfOld(120000);
            resetAndPlayIntro();
        }
    }

    Item {
        anchors.fill: parent
        scale: 0.95 + (0.05 * introMain)
        opacity: introMain

        Rectangle {
            anchors.fill: parent
            radius: ThemeBackend.borderRadius
            id: skyBg
            color: "transparent"
            clip: true

            function sky(hex) {
                const h = String(hex).toUpperCase();
                const m = {
                    "#FFB814": ["#416CB8", "#6692BC"], "#E9B44C": ["#416CB8", "#6692BC"],
                    "#FFD76E": ["#1B2760", "#2B4170"], "#A9B4E8": ["#1F3A8F", "#0E1A4A"],
                    "#D9B77A": ["#4270B8", "#6791BB"],
                    "#9AA0D0": ["#3A4F8C", "#162450"],
                    "#8FA3BF": ["#6A6FB0", "#9A8FC0"],
                    "#7B85A8": ["#2B3158", "#4A5282"],
                    "#93A9B5": ["#5F7480", "#93A5AE"],
                    "#7FA7CC": ["#52807C", "#5A9BA5"], "#5B8FC9": ["#34495C", "#5A7080"],
                    "#6F8BC0": ["#8A6FB0", "#4F7F86"], "#5170B8": ["#303560", "#50588A"],
                    "#B7D3E8": ["#6F93B8", "#B5CDE0"], "#AEB9E6": ["#3A4672", "#6E7DAA"],
                    "#8D7CC9": ["#2E2A4F", "#5A5088"], "#7763B3": ["#2E2A4F", "#5A5088"]
                };
                return m[h] || ["#4270B8", "#6791BB"];
            }
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.alpha(skyBg.sky(window.activeWeatherHex)[0], 1.0) }
                GradientStop { position: 1.0; color: Qt.alpha(skyBg.sky(window.activeWeatherHex)[1], 1.0) }
            }

            Loader { anchors.fill: parent; source: Qt.resolvedUrl("WeatherFx.qml"); onLoaded: { item.hex = Qt.binding(() => window.activeWeatherHex); item.opacity = Qt.binding(() => window.introAmbient); item.running = Qt.binding(() => window.visible) } }

            WallpaperBlur {
                z: -1
                anchors.fill: parent
                topLeftRadius: parent.topLeftRadius
                topRightRadius: parent.topRightRadius
                bottomLeftRadius: parent.bottomLeftRadius
                bottomRightRadius: parent.bottomRightRadius
            }

            Rectangle {
                width: parent.width * 0.5; height: width; radius: width / 2
                x: parent.width * 0.75 - width / 2
                y: parent.height * 0.3 - height / 2
                opacity: 0 * window.introAmbient
                color: "#ffffff"
                Behavior on color { ColorAnimation { duration: 1000 } }

                transform: Translate {
                    SequentialAnimation on x {
                        loops: Animation.Infinite
                        running: window.visible
                        NumberAnimation { from: window.s(350); to: -window.s(350); duration: 30000; easing.type: Easing.InOutSine }
                        NumberAnimation { from: -window.s(350); to: window.s(350); duration: 30000; easing.type: Easing.InOutSine }
                    }
                    SequentialAnimation on y {
                        loops: Animation.Infinite
                        running: window.visible
                        NumberAnimation { from: 0; to: window.s(200); duration: 15000; easing.type: Easing.OutSine }
                        NumberAnimation { from: window.s(200); to: -window.s(200); duration: 30000; easing.type: Easing.InOutSine }
                        NumberAnimation { from: -window.s(200); to: 0; duration: 15000; easing.type: Easing.InSine }
                    }
                }
            }

            Rectangle {
                width: parent.width * 0.6; height: width; radius: width / 2
                x: parent.width * 0.25 - width / 2
                y: parent.height * 0.7 - height / 2
                opacity: 0 * window.introAmbient
                color: "#ffffff"
                Behavior on color { ColorAnimation { duration: 1000 } }

                transform: Translate {
                    SequentialAnimation on x {
                        loops: Animation.Infinite
                        running: window.visible
                        NumberAnimation { from: 0; to: -window.s(300); duration: 18750; easing.type: Easing.OutSine }
                        NumberAnimation { from: -window.s(300); to: window.s(300); duration: 37500; easing.type: Easing.InOutSine }
                        NumberAnimation { from: window.s(300); to: 0; duration: 18750; easing.type: Easing.InSine }
                    }
                    SequentialAnimation on y {
                        loops: Animation.Infinite
                        running: window.visible
                        NumberAnimation { from: -window.s(250); to: window.s(250); duration: 37500; easing.type: Easing.InOutSine }
                        NumberAnimation { from: window.s(250); to: -window.s(250); duration: 37500; easing.type: Easing.InOutSine }
                    }
                }
            }

            Rectangle {
                width: parent.width * 0.45; height: width; radius: width / 2
                x: parent.width * 0.5 - width / 2
                y: parent.height * 0.5 - height / 2
                opacity: 0 * window.introAmbient
                color: "#ffffff"
                Behavior on color { ColorAnimation { duration: 1000 } }

                transform: Translate {
                    SequentialAnimation on x {
                        loops: Animation.Infinite
                        running: window.visible
                        NumberAnimation { from: window.s(400); to: -window.s(400); duration: 25000; easing.type: Easing.InOutSine }
                        NumberAnimation { from: -window.s(400); to: window.s(400); duration: 25000; easing.type: Easing.InOutSine }
                    }
                    SequentialAnimation on y {
                        loops: Animation.Infinite
                        running: window.visible
                        NumberAnimation { from: 0; to: -window.s(350); duration: 12500; easing.type: Easing.OutSine }
                        NumberAnimation { from: -window.s(350); to: window.s(350); duration: 25000; easing.type: Easing.InOutSine }
                        NumberAnimation { from: window.s(350); to: 0; duration: 12500; easing.type: Easing.InSine }
                    }
                }
            }

            Item {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: window.centerOffset
                anchors.horizontalCenterOffset: window.viewMode === "weather" ? -window.s(175) : 0
                visible: window.viewMode !== "calendar"
                z: 0
                opacity: window.introAmbient * window.weatherContentOpacity

                Text {
                    id: parallaxIcon
                    anchors.centerIn: parent
                    text: {
                        if (!window.weatherData) return "";
                        if (window.weatherView === 1 && window.weatherData.current_icon) return window.weatherData.current_icon;
                        if (window.weatherData.forecast && window.weatherData.forecast[window.weatherView]) return window.weatherData.forecast[window.weatherView].icon;
                        return "";
                    }
                    font.family: ThemeBackend.fontFamily
                    font.pixelSize: window.s(520)
                    color: window.activeWeatherHex
                    Behavior on color { ColorAnimation { duration: 1500 } }

                    opacity: 0.015
                    SequentialAnimation on opacity {
                        loops: Animation.Infinite
                        running: window.visible
                        NumberAnimation { from: 0.015; to: 0.018; duration: 5625; easing.type: Easing.OutSine }
                        NumberAnimation { from: 0.018; to: 0.012; duration: 11250; easing.type: Easing.InOutSine }
                        NumberAnimation { from: 0.012; to: 0.015; duration: 5625; easing.type: Easing.InSine }
                    }

                    transform: [
                        Translate {
                            SequentialAnimation on y {
                                loops: Animation.Infinite
                                running: window.visible
                                NumberAnimation { to: -window.s(8); duration: 6000; easing.type: Easing.InOutSine }
                                NumberAnimation { to: 0; duration: 6000; easing.type: Easing.InOutSine }
                            }
                        },
                        Translate { x: window.weatherContentOffset * 2 }
                    ]
                }
            }

            Item {
                id: centralHub
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: window.viewMode === "weather" ? -window.s(175) : 0
                visible: window.viewMode !== "calendar"
                anchors.verticalCenterOffset: window.centerOffset
                width: window.s(1)
                height: window.s(1)
                z: 5

                opacity: introClock
                scale: 0.85 + (0.15 * introClock)

                transform: [
                    Translate { y: window.s(25) * (1.0 - introClock) },
                    Translate {
                        SequentialAnimation on y {
                            loops: Animation.Infinite
                            running: window.visible
                            NumberAnimation { to: -window.s(6); duration: 4500; easing.type: Easing.InOutSine }
                            NumberAnimation { to: 0; duration: 4500; easing.type: Easing.InOutSine }
                        }
                    },
                    Rotation {
                        axis { x: 1; y: 0; z: 0 }
                        SequentialAnimation on angle {
                            loops: Animation.Infinite; running: window.visible
                            NumberAnimation { to: 1.5; duration: 4800; easing.type: Easing.InOutSine }
                            NumberAnimation { to: -1.5; duration: 4800; easing.type: Easing.InOutSine }
                        }
                    },
                    Rotation {
                        axis { x: 0; y: 1; z: 0 }
                        SequentialAnimation on angle {
                            loops: Animation.Infinite; running: window.visible
                            NumberAnimation { to: 1.2; duration: 5500; easing.type: Easing.InOutSine }
                            NumberAnimation { to: -1.2; duration: 5500; easing.type: Easing.InOutSine }
                        }
                    },
                    Rotation {
                        axis { x: 0; y: 0; z: 1 }
                        SequentialAnimation on angle {
                            loops: Animation.Infinite; running: window.visible
                            NumberAnimation { to: 0.8; duration: 6200; easing.type: Easing.InOutSine }
                            NumberAnimation { to: -0.8; duration: 6200; easing.type: Easing.InOutSine }
                        }
                    }
                ]

                ShaderEffect {
                    id: orbitCanvas
                    z: -10
                    anchors.centerIn: parent
                    width: window.s(680)
                    height: window.s(320)
                    opacity: 0.35

                    property vector2d itemSize: Qt.vector2d(width, height)
                    property vector2d radii: Qt.vector2d(window.s(window.viewMode === "weather" ? 290 : 268), window.s(window.viewMode === "weather" ? 180 : 124))
                    property vector2d dash: Qt.vector2d(window.s(4), window.s(12))
                    property real lineWidth: Math.max(1, window.s(2))
                    property color color: Qt.alpha(window.textAccent, 0.45)

                    fragmentShader: "file://" + Caching.assetsPath + "/shaders/ui/dashed_ellipse.frag.qsb"

                    SequentialAnimation on scale {
                        loops: Animation.Infinite
                        running: window.visible
                        NumberAnimation { to: 1.012; duration: 4000; easing.type: Easing.InOutSine }
                        NumberAnimation { to: 1.0; duration: 4000; easing.type: Easing.InOutSine }
                    }

                    Behavior on opacity { NumberAnimation { duration: 1500 } }
                }

                ColumnLayout {
                    anchors.centerIn: parent
                    spacing: 0
                    z: 0
                    scale: 0.98 + (0.02 * window.secondPulse)

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: String(DateTime.time).replace(/(\d+:\d\d):\d\d/, "$1")
                        font.family: ThemeBackend.fontFamily
                        font.weight: Font.Black
                        font.pixelSize: {
                            let baseSize = window.s(84);
                            let len = (DateTime.time || "").length;
                            if (len <= 5) return baseSize;
                            let scaleFactor = Math.min(1.0, Math.pow(5 / len, 0.7));
                            return Math.round(Math.max(window.s(36), baseSize * scaleFactor));
                        }
                        color: window.text
                        style: Text.Outline
                        styleColor: Qt.alpha(window.crust, 0.4)
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: DateTime.fullDate
                        font.family: ThemeBackend.fontFamily
                        font.weight: Font.Bold
                        font.pixelSize: window.s(16)
                        color: window.subtext0
                        opacity: 0.9
                    }
                }

                Item {
                    id: hourRing
                    anchors.fill: parent
                    opacity: window.weatherContentOpacity
                    scale: window.transitionScale
                    transform: Translate { x: window.weatherContentOffset * 1.5 }

                    MouseArea {
                        z: -1000
                        width: window.s(700); height: window.s(480)
                        x: -width / 2; y: -height / 2
                        preventStealing: true
                        onPressed: m => window.ringPress(mapToItem(hourRing, m.x, m.y))
                        onPositionChanged: m => window.ringMove(mapToItem(hourRing, m.x, m.y))
                        onReleased: window.ringRelease()
                        onCanceled: window.ringRelease()
                    }

                    Repeater {
                        id: hourRepeater
                        model: window.hourSlots(window.weatherView)
                        onModelChanged: { hourSpring.stop(); window.hourDrag = 0; }

                        delegate: Item {
                            property int mCount: hourRepeater.count
                            property bool isToday: !!window && window.weatherView === 1
                            property bool isHighlighted: isToday && !!window && index === window.activeHourIndex
                            property color nowHex: (window && window.weatherData && window.weatherData.current_hex) || "#AFC3E0"
                            property color nowBg: Qt.darker(nowHex, 2.6)

                            property real rx: window.s(window.viewMode === "weather" ? 290 : 268) * orbitCanvas.scale
                            property real ry: window.s(window.viewMode === "weather" ? 180 : 124) * orbitCanvas.scale

                            property real relIdx: index - window.hourHome - window.hourDrag
                            property real targetAngleDeg: 120 - relIdx * 30
                            property real orbitOffset: 0
                            property real osc: isToday ? (Math.sin(window.globalOscPhase + index) * 2.5) : 0
                            property real rad: (targetAngleDeg + orbitOffset + osc + window.transitionSpin) * (Math.PI / 180)

                            property real depthFactor: (Math.sin(rad) + 1.0) / 2.0

                            x: Math.cos(rad) * rx - width / 2
                            y: Math.sin(rad) * ry - height / 2
                            z: isHighlighted ? (Math.sin(rad) * window.s(100) + 10) : (Math.sin(rad) * window.s(100))

                            property real baseScale: isHighlighted ? (0.80 + 0.55 * depthFactor) : (0.68 + 0.42 * depthFactor)
                            property real hoverScale: hrMa.containsMouse && !isHighlighted ? 1.04 : 1.0
                            Behavior on hoverScale { NumberAnimation { duration: 150 } }

                            scale: baseScale * hoverScale

                            opacity: (isHighlighted ? (0.75 + 0.25 * depthFactor) : (0.55 + 0.45 * depthFactor)) * Math.max(0, Math.min(1, 6 - Math.abs(relIdx)))

                            width: window.s(60)
                            height: window.s(98)

                            Rectangle {
                                anchors.fill: parent
                                radius: Math.min(window.s(26), ThemeBackend.borderRadius * 1.75)
                                color: hourGlass.active ? "transparent" : (isHighlighted ? nowBg : Qt.rgba(1, 1, 1, hrMa.containsMouse ? 0.22 : 0.14))

                                GlassFill {
                                    id: hourGlass
                                    anchors.fill: parent
                                    radius: parent.radius
                                    forceClear: true
                                    tintColor: window ? (isHighlighted ? nowBg : window.surface0) : ThemeBackend.surface0
                                    tintAmount: isHighlighted ? 0.4 : 0.2
                                    tintStrength: 1.0
                                    press: hrMa.pressed ? 0.8 : (hrMa.containsMouse ? 0.25 : 0)
                                    Behavior on press { NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                                }

                                Behavior on color { ColorAnimation { duration: 150 } }

                                Rectangle {
                                    anchors.fill: parent
                                    radius: parent.radius
                                    visible: isHighlighted
                                    border.width: 1
                                    border.color: Qt.alpha(Qt.lighter(String(nowHex).toUpperCase() === "#E9B44C" || String(nowHex).toUpperCase() === "#D9B77A" ? "#6FA8E8" : nowHex, 1.3), 0.45)
                                    gradient: Gradient {
                                        GradientStop { position: 0.0; color: skyBg.sky(nowHex)[0] }
                                        GradientStop { position: 1.0; color: skyBg.sky(nowHex)[1] }
                                    }
                                }

                                ColumnLayout {
                                    anchors.centerIn: parent
                                    spacing: window.s(3)

                                    Text {
                                        Layout.alignment: Qt.AlignHCenter
                                        text: modelData ? (isHighlighted ? "Now" : window.to12h(modelData.time)) : ""
                                        font.family: ThemeBackend.fontFamily
                                        font.weight: Font.Bold
                                        font.pixelSize: window.s(13)
                                        color: "#FFFFFF"
                                        style: Text.Outline
                                        styleColor: Qt.rgba(0, 0, 0, 0.55)
                                        Behavior on color { ColorAnimation { duration: 150 } }
                                    }

                                    Image {
                                        Layout.alignment: Qt.AlignHCenter
                                        Layout.preferredWidth: window.s(38)
                                        Layout.preferredHeight: window.s(38)
                                        sourceSize: Qt.size(128, 128)
                                        fillMode: Image.PreserveAspectFit
                                        source: window.wxIcon(isHighlighted ? nowHex : (modelData ? modelData.hex : ""))
                                    }

                                    Text {
                                        visible: false
                                        Layout.alignment: Qt.AlignHCenter
                                        text: (isHighlighted && Weather.currentIcon !== "") ? Weather.currentIcon : modelData ? (modelData.icon || (window.weatherData && window.weatherData.forecast[window.weatherView] ? window.weatherData.forecast[window.weatherView].icon : "")) : ""
                                        font.family: ThemeBackend.fontFamily
                                        font.pixelSize: window.s(32)
                                        id: hourIcon
                                        color: isHighlighted ? Qt.lighter(nowHex, 1.35) : (modelData ? (modelData.hex || window.text) : window.text)
                                        layer.enabled: true
                                        layer.effect: LinearGradient {
                                            start: Qt.point(width * 0.2, 0)
                                            end: Qt.point(width * 0.8, height)
                                            gradient: Gradient {
                                                GradientStop { position: 0.15; color: window.wxStops(isHighlighted ? nowHex : (modelData ? modelData.hex : ""))[0] }
                                                GradientStop { position: 0.42; color: window.wxStops(isHighlighted ? nowHex : (modelData ? modelData.hex : ""))[1] }
                                                GradientStop { position: 0.62; color: window.wxStops(isHighlighted ? nowHex : (modelData ? modelData.hex : ""))[2] }
                                                GradientStop { position: 0.88; color: window.wxStops(isHighlighted ? nowHex : (modelData ? modelData.hex : ""))[3] }
                                            }
                                        }
                                    }

                                    Text {
                                        Layout.alignment: Qt.AlignHCenter
                                        text: (isHighlighted && Weather.currentTemp !== "") ? (Weather.currentTemp + "°") : modelData ? (modelData.temp + "°") : ""
                                        font.family: ThemeBackend.fontFamily
                                        font.weight: Font.Black
                                        font.pixelSize: window.s(14.5)
                                        color: "#FFFFFF"
                                        style: Text.Outline
                                        styleColor: Qt.rgba(0, 0, 0, 0.55)
                                    }
                                }
                            }
                            MouseArea {
                                id: hrMa
                                anchors.fill: parent
                                hoverEnabled: true
                                preventStealing: true
                                cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                                onPressed: m => window.ringPress(mapToItem(hourRing, m.x, m.y))
                                onPositionChanged: m => { if (pressed) window.ringMove(mapToItem(hourRing, m.x, m.y)); }
                                onReleased: window.ringRelease()
                                onCanceled: window.ringRelease()
                            }
                        }
                    }
                }
            }

                Rectangle { anchors.fill: parent; radius: ThemeBackend.borderRadius; color: "#000000"; visible: window.viewMode === "calendar"; z: 9 }
            Rectangle {
                id: calendarRect
                visible: window.viewMode !== "weather"
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: window.s(window.viewMode === "calendar" ? 14 : 40)
                width: window.viewMode === "calendar" ? parent.width - window.s(28) : window.s(310)
                height: window.viewMode === "calendar" ? parent.height - window.s(28) : window.s(350)
                color: "#000000"
                radius: ThemeBackend.borderRadius
                z: 10


                opacity: introCalendar
                transform: Translate { x: -window.s(40) * (1.0 - introCalendar) }

                HoverHandler { id: calHover }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.topMargin: window.s(12)
                    anchors.bottomMargin: window.s(12)
                    anchors.leftMargin: window.s(16)
                    anchors.rightMargin: window.s(16)
                    spacing: 0

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.bottomMargin: window.s(14)
                        layoutDirection: I18n.layoutDirection

                        IconButton {
                            Layout.preferredWidth: window.s(28)
                            Layout.preferredHeight: window.s(28)
                            size: window.s(28)
                            cornerRadius: window.s(8)
                            buttonIcon: "󰃭"
                            iconFontSize: window.s(14)
                            accentColor: window.surface0
                            textColor: window.text
                            opacity: window.targetMonthOffset !== 0 ? 1.0 : 0.0
                            visible: opacity > 0
                            Behavior on opacity { NumberAnimation { duration: 250 } }
                            onClicked: { if (window.targetMonthOffset !== 0) window.setMonthOffset(0) }
                        }

                        IconButton {
                            Layout.preferredWidth: window.s(28)
                            Layout.preferredHeight: window.s(28)
                            size: window.s(28)
                            cornerRadius: window.s(8)
                            buttonIcon: I18n.rtl ? "" : ""
                            iconFontSize: window.s(14)
                            accentColor: window.surface0
                            textColor: window.text
                            onClicked: window.setMonthOffset(window.targetMonthOffset - 1)
                        }

                        Text {
                            Layout.fillWidth: true
                            text: window.targetMonthName.toUpperCase()
                            font.family: ThemeBackend.fontFamily
                            font.weight: Font.Black
                            font.pixelSize: window.s(14)
                            fontSizeMode: Text.Fit
                            minimumPixelSize: window.s(8)
                            color: window.text
                            horizontalAlignment: Text.AlignHCenter

                            opacity: window.calendarContentOpacity
                            transform: Translate { x: window.calendarContentOffset }
                        }

                        IconButton {
                            Layout.preferredWidth: window.s(28)
                            Layout.preferredHeight: window.s(28)
                            size: window.s(28)
                            cornerRadius: window.s(8)
                            buttonIcon: I18n.rtl ? "" : ""
                            iconFontSize: window.s(14)
                            accentColor: window.surface0
                            textColor: window.text
                            onClicked: window.setMonthOffset(window.targetMonthOffset + 1)
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.bottomMargin: window.s(4)
                        layoutDirection: I18n.layoutDirection

                        Repeater {
                            model: [I18n.t("calendar.days.mo"), I18n.t("calendar.days.tu"), I18n.t("calendar.days.we"), I18n.t("calendar.days.th"), I18n.t("calendar.days.fr"), I18n.t("calendar.days.sa"), I18n.t("calendar.days.su")]
                            Text {
                                Layout.fillWidth: true
                                text: modelData
                                font.family: ThemeBackend.fontFamily
                                font.weight: Font.Black
                                font.pixelSize: window.s(11.5)
                                color: window.overlay0
                                horizontalAlignment: Text.AlignHCenter
                            }
                        }
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        columns: 7
                        rowSpacing: window.s(2)
                        columnSpacing: window.s(3)
                        layoutDirection: I18n.layoutDirection

                        opacity: window.calendarContentOpacity
                        transform: Translate { x: window.calendarContentOffset }

                        Repeater {
                            model: calendarModel
                            ClickButton {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                enabled: false
                                buttonText: dayNum
                                textFontSize: window.s(window.viewMode === "calendar" ? 15 : 11.5)
                                cornerRadius: window.s(5)
                                horizontalPadding: 0
                                accentColor: isToday ? window.textAccent : ((ThemeBackend.liquidGlass && !isCurrentMonth) ? window.surface0 : "transparent")
                                glassTintScale: isToday ? 2.6 : 1.0
                                textColor: ThemeBackend.liquidGlass ? (isCurrentMonth ? window.text : window.subtext0) : (isToday ? window.base : (isCurrentMonth ? window.text : window.surface0))
                            }
                        }
                    }
                }
            }

            Item {
                id: weatherContainer
                visible: window.viewMode !== "calendar"
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.rightMargin: window.s(window.viewMode === "weather" ? 14 : 40)
                width: window.s(320)
                height: window.viewMode === "weather" ? parent.height - window.s(28) : window.s(430)
                z: 10

                opacity: introWeather
                transform: Translate { x: window.s(40) * (1.0 - introWeather) }

                ColumnLayout {
                    anchors.fill: parent
                    spacing: window.s(12)

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignRight | Qt.AlignTop
                        spacing: window.s(14)
                        layoutDirection: I18n.layoutDirection

                        IconButton {
                            Layout.preferredWidth: window.s(28)
                            Layout.preferredHeight: window.s(28)
                            size: window.s(28)
                            cornerRadius: window.s(8)
                            buttonIcon: I18n.rtl ? "" : ""
                            iconFontSize: window.s(12)
                            accentColor: window.surface0
                            textColor: isHoveredOrHighlighted ? window.textAccent : window.overlay1
                            onClicked: window.setWeatherView(window.targetWeatherView - 1)
                        }

                        Text {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            text: window.weatherData && window.weatherData.forecast[window.weatherView] ? window.weatherData.forecast[window.weatherView].day_full.toUpperCase() : I18n.t("calendar.loading")
                            font.family: ThemeBackend.fontFamily
                            font.weight: Font.Black
                            font.pixelSize: window.s(15)
                            fontSizeMode: Text.Fit
                            minimumPixelSize: window.s(8)
                            color: window.text
                        }

                        IconButton {
                            Layout.preferredWidth: window.s(28)
                            Layout.preferredHeight: window.s(28)
                            size: window.s(28)
                            cornerRadius: window.s(8)
                            buttonIcon: I18n.rtl ? "" : ""
                            iconFontSize: window.s(12)
                            accentColor: window.surface0
                            textColor: isHoveredOrHighlighted ? window.textAccent : window.overlay1
                            onClicked: window.setWeatherView(window.targetWeatherView + 1)
                        }
                    }

                    ColumnLayout {
                        Layout.alignment: Qt.AlignRight
                        spacing: 0

                        Text {
                            Layout.alignment: Qt.AlignRight
                            text: (window.weatherData && window.weatherData.offline ? "--" : window.displayedTemp.toFixed(1)) + (Weather.unitSym || "°")
                            font.family: ThemeBackend.fontFamily
                            font.weight: Font.Black
                            font.pixelSize: window.s(68)
                            color: window.tempGlowColor
                            style: Text.Outline
                            styleColor: window.isTempAnimating ? Qt.alpha(window.tempGlowColor, 0.5) : Qt.alpha(window.crust, 0.4)

                            Behavior on color { ColorAnimation { duration: 250 } }
                            Behavior on styleColor { ColorAnimation { duration: 250 } }
                        }

                        RowLayout {
    Layout.alignment: Qt.AlignRight
    spacing: window.s(4)
    Image {
        Layout.preferredWidth: window.s(15)
        Layout.preferredHeight: window.s(15)
        sourceSize: Qt.size(window.s(30), window.s(30))
        source: Qt.resolvedUrl("../assets/weather/pin.svg")
    }
    Text {
                            Layout.alignment: Qt.AlignRight
                            Layout.maximumWidth: window.s(320)
                            horizontalAlignment: Text.AlignRight
                            text: (typeof Location !== "undefined" && Location.city && Location.city !== "") ? Location.city : (window.weatherData && window.weatherData.city ? window.weatherData.city : "")
                            font.family: ThemeBackend.fontFamily
                            font.weight: Font.Bold
                            font.pixelSize: window.s(14)
                            color: window.text
                            elide: Text.ElideRight
                            visible: text !== ""
                        }
}

                        Text {
                            Layout.alignment: Qt.AlignRight
                            Layout.maximumWidth: window.s(320)
                            Layout.topMargin: window.s(4)
                            horizontalAlignment: Text.AlignRight
                            text: window.weatherData && window.weatherData.forecast[window.weatherView] ? window.weatherData.forecast[window.weatherView].desc : ""
                            font.family: ThemeBackend.fontFamily
                            font.weight: Font.Medium
                            font.pixelSize: window.s(13)
                            wrapMode: Text.WordWrap
                            color: window.textAccent
                            Behavior on color { ColorAnimation { duration: 1000 } }

                            opacity: window.weatherContentOpacity
                            Behavior on opacity { NumberAnimation { duration: 250 } }
                        }
                    }

                    Item { Layout.fillHeight: true }

                    GridLayout {
                        Layout.alignment: Qt.AlignRight | Qt.AlignBottom
                        columns: 2
                        rowSpacing: window.s(8)
                        columnSpacing: window.s(8)
                        layoutDirection: I18n.layoutDirection

                        Repeater {
                            model: 6

                            ClickButton {
                                Layout.preferredWidth: window.s(150)
                                Layout.preferredHeight: window.s(66)
                                cornerRadius: window.s(9)
                                horizontalPadding: window.s(16)
                                contentAlignment: Qt.AlignLeft
                                readonly property int k: index - 2

                                property var forecast: window.weatherData && window.weatherData.forecast[window.targetWeatherView] ? window.weatherData.forecast[window.targetWeatherView] : null

                                iconSource: Qt.resolvedUrl("../assets/weather/" + ["sunrise", "sunset", "tile-wind", "tile-humid", "tile-rain", "tile-feels"][index] + ".svg")
                                buttonText: window.weatherData && window.weatherData.offline ? "--" : forecast ? (
                                    k < 0 ? window.to12h(k === -2 ? forecast.sunrise : forecast.sunset) :
                                    k === 0 ? forecast.wind + (Weather.unit === "imperial" ? "mph" : "m/s") :
                                    k === 1 ? forecast.humidity + "%" :
                                    k === 2 ? forecast.pop + "%" :
                                    forecast.feels_like + "°"
                                ) : ""
                                subText: k === -2 ? "Sunrise" : k === -1 ? "Sunset" : k === 0 ? I18n.t("calendar.weather.wind") : k === 1 ? I18n.t("calendar.weather.humid") : k === 2 ? I18n.t("calendar.weather.rain") : I18n.t("calendar.weather.feels")

                                iconFontSize: window.s(32)
                                iconTint: ([["#D2E6E3", "#B4D3CF", "#8FBAB5", "#6F9E99"], ["#CFE2F7", "#A6C6EC", "#75A3D9", "#4A7FBF"], ["#D8DEF2", "#B7C0E4", "#919ED0", "#6D7BB8"], ["#F3D9A4", "#EBBE78", "#DA9858", "#C4703F"]][k] || [])
                                textFontSize: k < 0 ? window.s(18) : window.s(22)

                                accentColor: Qt.rgba(1, 1, 1, 0.16)
                                textColor: isHoveredOrHighlighted ? "#FFFFFF" : Qt.rgba(1, 1, 1, 0.85)
                            }
                        }
                    }
                }
            }
        }
    }
}
