import QtQuick
import Quickshell
import Quickshell.Io
import shell.services
import "../kit" as K

Item {
    id: root

    required property var scene
    required property string lane
    property bool present: true

    // state comes from swaync itself (swaync-client -swb streams JSON)
    property string alt: "none"
    property int count: 0
    readonly property bool dnd: alt.indexOf("dnd") === 0
    readonly property bool pending: alt.endsWith("notification")
    readonly property string hintText: {
        const amount = count + (count === 1 ? " notification" : " notifications");
        return dnd ? "Do not disturb, " + amount : amount;
    }

    Process {
        id: watcher
        running: true
        command: ["swaync-client", "-swb"]
        stdout: SplitParser {
            onRead: line => {
                try {
                    const data = JSON.parse(line);
                    root.alt = String(data.alt || "none");
                    const parsed = parseInt(data.text);
                    root.count = isNaN(parsed) ? (root.pending ? 1 : 0) : parsed;
                } catch (error) {}
            }
        }
    }

    // swaync restarted or started late: reconnect
    Timer {
        interval: 3000
        repeat: true
        running: !watcher.running
        onTriggered: watcher.running = true
    }

    implicitWidth: body.implicitWidth + 2 * K.Style.hitPad
    implicitHeight: K.Style.barH
    height: K.Style.barH

    Item {
        id: body
        anchors.centerIn: parent
        implicitWidth: K.Style.barIcon
            + (badge.visible ? Math.max(0, badge.implicitWidth - K.Style.s1) : 0)
        implicitHeight: Math.max(K.Style.barIcon, badge.implicitHeight)
        width: implicitWidth
        height: implicitHeight
        scale: press.pressScale

        K.Glyph {
            id: bell
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            name: root.dnd ? "notifications_paused" : "notifications"
            size: K.Style.barIcon
            tone: "dim"
            filled: root.dnd || root.pending
        }

        K.Badge {
            id: badge
            anchors.left: bell.right
            anchors.leftMargin: -K.Style.s1
            anchors.verticalCenter: parent.verticalCenter
            count: 0
        }
    }

    K.Press {
        id: press
        radius: K.Style.radius
        onClicked: Quickshell.execDetached(["swaync-client", "-t", "-sw"])
        onRightClicked: Quickshell.execDetached(["swaync-client", "-d", "-sw"])
    }

    K.Hint {
        target: root
        text: root.hintText
        shown: press.hovered
    }
}
