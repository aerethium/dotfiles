import QtQuick
import Quickshell
import "../kit" as K

Item {
    id: root

    required property var scene
    required property string lane
    property bool present: true

    implicitWidth: K.Style.barIcon + 2 * K.Style.hitPad
    implicitHeight: K.Style.barH
    height: K.Style.barH

    K.Glyph {
        anchors.centerIn: parent
        scale: press.pressScale
        name: "power_settings_new"
        size: K.Style.barIcon
        tone: "dim"
    }

    K.Press {
        id: press
        radius: K.Style.radius
        onClicked: Quickshell.execDetached(["sh", "-c",
            'XDG_CONFIG_HOME="$HOME/.config" XDG_STATE_HOME="$HOME/.local/state" '
            + 'XDG_CACHE_HOME="$HOME/.cache" exec qs -c MacShell ipc call spotlight actions'])
    }

    K.Hint {
        target: root
        text: "Session actions"
        shown: press.hovered
    }
}
