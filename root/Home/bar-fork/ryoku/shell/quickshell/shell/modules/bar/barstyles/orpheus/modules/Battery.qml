import QtQuick
import shell.services
import "../kit" as K

Item {
    id: root

    required property var scene
    required property string lane
    readonly property string badge: Battery.charging ? "bolt"
        : PowerProfiles.profile === "power-saver" ? "leaf" : ""
    Component.onCompleted: PowerProfiles.setActive(root, true)
    Component.onDestruction: PowerProfiles.setActive(root, false)
    property bool present: Battery.present

    readonly property real bodyWidth: 22 * K.Style.scale
    readonly property real bodyHeight: 11 * K.Style.scale
    readonly property real terminalWidth: 2 * K.Style.scale
    readonly property real terminalHeight: 5 * K.Style.scale
    readonly property bool critical: !Battery.charging && Battery.pct <= 15
    readonly property color levelColor: Battery.charging ? "#30D158" : Battery.pct <= 15 ? "#FF453A" : Battery.pct <= 40 ? "#FFD60A" : "#30D158"
    readonly property string hintText: Battery.pct + "% battery, "
        + (Battery.charging ? "charging" : Battery.full ? "full"
            : Battery.discharging ? "discharging" : "on AC")
        + (Battery.hasTime ? ", " + Battery.timeStr : "")

    implicitWidth: present ? batteryRow.implicitWidth + K.Style.hitPad * 2 : 0
    implicitHeight: K.Style.barH
    scale: batteryPress.pressScale

    Row {
        id: batteryRow

        anchors.centerIn: parent
        spacing: K.Style.s1

        Item {
            width: root.bodyWidth + root.terminalWidth + K.Style.scale
            height: K.Style.barH

            Rectangle {
                id: batteryBody

                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: root.bodyWidth
                height: root.bodyHeight
                radius: 3.5 * K.Style.scale
                color: "transparent"
                border.width: Math.max(1, K.Style.scale)
                border.color: K.Style.inkDim

                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: Math.max(2, 2 * K.Style.scale)
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(0, (parent.width - Math.max(4, 4 * K.Style.scale))
                        * Math.max(0, Math.min(1, Battery.pct / 100)))
                    height: Math.max(1, parent.height - Math.max(4, 4 * K.Style.scale))
                    radius: Math.min(2 * K.Style.scale, height / 2)
                    color: root.levelColor

                    Behavior on width {
                        enabled: !K.Style.still
                        NumberAnimation {
                            duration: K.Style.effects
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: K.Style.effectsCurve
                        }
                    }
                }
            }

            Rectangle {
                anchors.left: batteryBody.right
                anchors.leftMargin: K.Style.scale
                anchors.verticalCenter: batteryBody.verticalCenter
                width: root.terminalWidth
                height: root.terminalHeight
                radius: width / 2
                color: K.Style.inkDim
            }
            Canvas {
                id: badgeIcon
                property string kind: root.badge
                anchors.centerIn: batteryBody
                width: 11 * K.Style.scale
                height: width
                visible: kind !== ""
                onKindChanged: requestPaint()
                onWidthChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    c.reset();
                    c.scale(width / 10, height / 10);
                    c.beginPath();
                    if (kind === "bolt") {
                        c.moveTo(6, 0.3); c.lineTo(2, 5.6); c.lineTo(4.6, 5.6);
                        c.lineTo(4, 9.7); c.lineTo(8, 4.4); c.lineTo(5.4, 4.4);
                    } else {
                        c.moveTo(2.2, 7.8);
                        c.bezierCurveTo(1.3, 3.2, 4.2, 1.2, 8.8, 1.2);
                        c.bezierCurveTo(8.8, 5.8, 6.4, 8.8, 2.2, 7.8);
                        c.lineTo(1.2, 9.2);
                    }
                    c.closePath();
                    c.lineJoin = "round";
                    c.lineWidth = 1.4;
                    c.strokeStyle = "rgba(0,0,0,0.6)";
                    c.stroke();
                    c.fillStyle = "#ffffff";
                    c.fill();
                }
            }
        }

        K.Label {
            anchors.verticalCenter: parent.verticalCenter
            text: Battery.pct + "%"
            role: "barSub"
            tone: root.critical ? "alert" : "dim"
            numeric: true
        }
    }

    K.Press {
        id: batteryPress
        radius: K.Style.radius
        onClicked: mouse => root.scene.toggleCard("power", root)
    }

    K.Hint {
        target: root
        text: root.hintText
        shown: batteryPress.hovered
    }
}
