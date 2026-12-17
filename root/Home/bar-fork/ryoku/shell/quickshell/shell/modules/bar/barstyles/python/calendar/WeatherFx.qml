import QtQuick
import QtQuick.Shapes

Item {
    id: fx
    property color hex: "#8FA3BF"
    property bool running: true
    property real clock: 0
    clip: true

    // sun, stars, clouds, fog, drops, fall speed (px/s), drop length, snowflakes, lightning
    readonly property var cfg: {
        const m = {
            "#FFB814": { sun: 1.0 },
            "#E9B44C": { sun: 0.8, clouds: 1 },
            "#FFD76E": { stars: 45 },
            "#A9B4E8": { stars: 60, shoot: true },
            "#D9B77A": { sun: 0.7, clouds: 3 },
            "#9AA0D0": { stars: 30, clouds: 3 },
            "#8FA3BF": { clouds: 5 },
            "#7B85A8": { clouds: 7 },
            "#93A9B5": { fog: 7 },
            "#7FA7CC": { drops: 40, speed: 170, len: 8, clouds: 2 },
            "#6F8BC0": { drops: 30, speed: 150, len: 7, clouds: 3 },
            "#5B8FC9": { drops: 75, speed: 420, len: 18, clouds: 3 },
            "#5170B8": { drops: 100, speed: 500, len: 22, clouds: 4 },
            "#B7D3E8": { flakes: 55, clouds: 2 },
            "#AEB9E6": { flakes: 45, stars: 20 },
            "#8D7CC9": { drops: 85, speed: 520, len: 22, clouds: 4, flash: true },
            "#7763B3": { drops: 110, speed: 580, len: 24, clouds: 5, flash: true }
        };
        return m[String(hex).toUpperCase()] || { clouds: 3 };
    }

    function rnd(i, k) { const v = Math.sin(i * 12.9898 + k * 78.233) * 43758.5453; return v - Math.floor(v); }
    function wrap(v, span) { return ((v % span) + span) % span; }

    FrameAnimation { running: fx.running; onTriggered: fx.clock += frameTime }

    // sun: halo rings and slow rays
    Item {
        visible: !!fx.cfg.sun
        x: fx.width * 0.62; y: fx.height * 0.04
        opacity: fx.cfg.sun || 0
        Repeater {
            model: 3
            Rectangle {
                width: 110 + index * 90 + Math.sin(fx.clock * 0.7 + index) * 10
                height: width; radius: width / 2
                x: -width / 2; y: -width / 2
                color: "#FFE7A8"; opacity: 0.09 - index * 0.025
            }
        }
        Item {
            rotation: fx.clock * 4
            Repeater {
                model: 10
                Item {
                    rotation: index * 36
                    Rectangle { x: 75; y: -3; width: 120 + (index % 2) * 60; height: 6; radius: 3; color: "#FFE7A8"; opacity: 0.09 }
                }
            }
        }
    }

    // stars
    Repeater {
        model: fx.cfg.stars || 0
        Rectangle {
            width: 1.5 + fx.rnd(index, 3) * 2; height: width; radius: width / 2
            x: fx.rnd(index, 1) * fx.width; y: fx.rnd(index, 2) * fx.height * 0.75
            color: "#FFFFFF"
            opacity: 0.2 + 0.35 * Math.abs(Math.sin(fx.clock * (0.4 + fx.rnd(index, 4)) + index))
        }
    }
    Rectangle {
        readonly property real p: fx.wrap(fx.clock, 9) / 0.9
        visible: !!fx.cfg.shoot && p < 1
        x: fx.width * (0.75 - p * 0.3); y: fx.height * (0.08 + p * 0.25)
        width: 60; height: 1.5; rotation: -28
        color: "#FFFFFF"; opacity: 0.5 * Math.sin(p * Math.PI)
    }

    // clouds
    Repeater {
        model: fx.cfg.clouds || 0
        Shape {
            readonly property real k: 0.7 + fx.rnd(index, 5) * 0.9
            width: 200; height: 100; scale: k
            x: fx.wrap(fx.rnd(index, 6) * fx.width + fx.clock * (6 + fx.rnd(index, 7) * 10), fx.width + 400) - 300
            y: fx.rnd(index, 8) * fx.height * 0.45 - 20
            opacity: 0.07 + fx.rnd(index, 9) * 0.05
            preferredRendererType: Shape.CurveRenderer
            ShapePath {
                strokeWidth: -1; fillColor: "#FFFFFF"
                PathSvg { path: "M40 90 C5 90 5 45 42 45 C45 15 90 5 108 32 C128 12 170 25 165 52 C200 50 200 90 165 90 Z" }
            }
        }
    }

    // fog bands
    Repeater {
        model: fx.cfg.fog || 0
        Rectangle {
            width: fx.width * (0.5 + fx.rnd(index, 10) * 0.5); height: 16 + fx.rnd(index, 11) * 22; radius: height / 2
            x: (fx.width - width) / 2 + Math.sin(fx.clock * (0.1 + fx.rnd(index, 12) * 0.15) + index * 2) * fx.width * 0.3
            y: fx.height * (0.08 + index * 0.13)
            color: "#FFFFFF"; opacity: 0.08
        }
    }

    // drizzle and rain
    Repeater {
        model: fx.cfg.drops || 0
        Rectangle {
            readonly property real v: (fx.cfg.speed || 300) * (0.8 + fx.rnd(index, 13) * 0.4)
            readonly property real fall: fx.wrap(fx.rnd(index, 14) * (fx.height + 40) + fx.clock * v, fx.height + 40)
            width: 1.5; height: fx.cfg.len || 10; radius: 1; rotation: 12
            x: fx.rnd(index, 15) * (fx.width + 120) - fall * 0.21
            y: fall - 30
            color: "#E6F1FF"; opacity: 0.28 + fx.rnd(index, 16) * 0.2
        }
    }

    // snow
    Repeater {
        model: fx.cfg.flakes || 0
        Rectangle {
            width: 2.5 + fx.rnd(index, 17) * 4; height: width; radius: width / 2
            x: fx.rnd(index, 18) * fx.width + Math.sin(fx.clock * (0.5 + fx.rnd(index, 19)) + index) * 18
            y: fx.wrap(fx.rnd(index, 20) * (fx.height + 20) + fx.clock * (18 + fx.rnd(index, 21) * 30), fx.height + 20) - 10
            color: "#FFFFFF"; opacity: 0.3 + fx.rnd(index, 22) * 0.35
        }
    }

    // lightning: a soft flash and bolt every 7 seconds
    Item {
        id: storm
        anchors.fill: parent
        readonly property real p: fx.wrap(fx.clock, 7)
        visible: !!fx.cfg.flash && p < 0.35
        opacity: 1 - p / 0.35
        Rectangle { anchors.fill: parent; color: "#FFFFFF"; opacity: 0.08 }
        Shape {
            x: fx.width * (0.3 + fx.rnd(Math.floor(fx.clock / 7), 23) * 0.4)
            opacity: 0.45
            ShapePath {
                strokeWidth: -1; fillColor: "#FFF3C4"
                PathSvg { path: "M30 0 L4 75 L24 75 L10 140 L52 55 L30 55 L46 0 Z" }
            }
        }
    }
}
