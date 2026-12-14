pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Bluetooth
import shell.services
import "../kit" as K
import "../settings" as S

Item {
    id: root

    required property var scene
    required property string lane
    property bool present: glyphRow.implicitWidth > 0
    property real pressedX: 0

    readonly property var sinkAudio: Audio.sink && Audio.sink.audio
        ? Audio.sink.audio : null
    readonly property real volume: sinkAudio
        ? Math.max(0, Math.min(1, Number(sinkAudio.volume) || 0)) : 0
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property int connectedDevices: {
        if (!adapter || !adapter.enabled || !Bluetooth.devices)
            return 0;
        const devices = Bluetooth.devices.values;
        let count = 0;
        for (let index = 0; index < devices.length; ++index) {
            if (devices[index] && devices[index].connected)
                ++count;
        }
        return count;
    }

    implicitWidth: present ? glyphRow.implicitWidth + K.Style.hitPad : 0
    implicitHeight: K.Style.barH

    function enabledItem(name) {
        const items = S.Prefs.statusItems || [];
        return items.indexOf(name) >= 0;
    }

    function networkGlyph() {
        if (Network.kind === "ethernet")
            return "lan";
        if (Network.kind !== "wifi")
            return "signal_wifi_off";
        if (Network.level > 0.75)
            return "signal_wifi_4_bar";
        if (Network.level > 0.5)
            return "network_wifi_3_bar";
        if (Network.level > 0.25)
            return "network_wifi_2_bar";
        return "network_wifi_1_bar";
    }

    function volumeGlyph() {
        if (!sinkAudio || sinkAudio.muted || volume <= 0)
            return "volume_off";
        if (volume < 0.34)
            return "volume_mute";
        if (volume < 0.67)
            return "volume_down";
        return "volume_up";
    }

    function networkName() {
        if (Network.kind === "ethernet")
            return "Ethernet";
        if (Network.kind === "wifi")
            return Network.activeSsid || "Wi-Fi";
        return Network.wifiRadio ? "Wi-Fi disconnected" : "Wi-Fi off";
    }

    function stepVolume(steps) {
        if (!sinkAudio || steps === 0)
            return;
        sinkAudio.volume = Math.max(0, Math.min(1, volume + steps * 0.05));
    }

    Row {
        id: glyphRow
        anchors.centerIn: parent
        spacing: 2 * K.Style.scale

        // Wi-Fi + Bluetooth: one module
        Item {
            id: netGroup
            visible: netRow.implicitWidth > 0
            width: visible ? netRow.implicitWidth + K.Style.hitPad * 2 : 0
            height: K.Style.barH

            Row {
                id: netRow
                anchors.centerIn: parent
                spacing: K.Style.barGap
                scale: netPress.pressScale

                Item {
                    id: wifiItem
                    readonly property bool shown: root.enabledItem("wifi")
                    visible: shown
                    width: shown ? K.Style.barIcon : 0
                    height: K.Style.barH
                    K.Glyph {
                        anchors.centerIn: parent
                        name: root.networkGlyph()
                        size: K.Style.barIcon
                        tone: Network.kind === "" ? "faint" : "dim"
                        filled: Network.kind !== ""
                    }
                }

                Item {
                    id: bluetoothItem
                    readonly property bool shown: root.enabledItem("bluetooth") && root.adapter !== null
                    visible: shown
                    width: shown ? K.Style.barIcon : 0
                    height: K.Style.barH
                    K.Glyph {
                        anchors.centerIn: parent
                        name: !root.adapter || !root.adapter.enabled ? "bluetooth_disabled"
                            : root.connectedDevices > 0 ? "bluetooth_connected" : "bluetooth"
                        size: K.Style.barIcon
                        tone: root.adapter && root.adapter.enabled ? "dim" : "faint"
                        filled: root.adapter && root.adapter.enabled
                    }
                }
            }

            K.Press {
                id: netPress
                radius: K.Style.radius
                onClicked: root.scene.openPython("network", "wifi")
                onRightClicked: root.scene.openCard("controls", root, { page: "wifi" })
            }

            K.Hint {
                target: netGroup
                text: root.networkName() + ", Bluetooth "
                    + (root.adapter && root.adapter.enabled
                        ? root.connectedDevices + " connected" : "off")
                shown: netPress.hovered
            }
        }

        // Volume: alone
        Item {
            id: volumeItem
            readonly property bool shown: root.enabledItem("volume")
            visible: shown
            width: shown ? K.Style.barIcon + K.Style.hitPad * 2 : 0
            height: K.Style.barH

            K.Glyph {
                anchors.centerIn: parent
                scale: volumePress.pressScale
                name: root.volumeGlyph()
                // the off / mute shapes are drawn small, so enlarge them
                size: K.Style.barIcon * (root.volumeGlyph() === "volume_off"
                    || root.volumeGlyph() === "volume_mute" ? 1.18 : 1)
                tone: !root.sinkAudio ? "faint"
                    : (root.volume > 0.7 && !root.sinkAudio.muted) ? "alert" : "dim"
                filled: root.sinkAudio && !root.sinkAudio.muted && root.volume > 0
            }

            K.Press {
                id: volumePress
                radius: K.Style.radius
                wheelSteps: true
                onClicked: root.scene.openPython("volume", "")
                onRightClicked: { if (root.sinkAudio) root.sinkAudio.muted = !root.sinkAudio.muted; }
                onWheel: steps => root.stepVolume(steps)
            }

            K.Hint {
                target: volumeItem
                text: "Volume " + Math.round(root.volume * 100) + "%"
                    + (root.sinkAudio && root.sinkAudio.muted ? " (muted)" : "")
                shown: volumePress.hovered
            }
        }

        // Microphone: alone (only shown while muted); click unmutes
        Item {
            id: microphoneItem
            readonly property bool shown: root.enabledItem("mic") && Toggles.micMuted
            visible: shown
            width: shown ? K.Style.barIcon + K.Style.hitPad * 2 : 0
            height: K.Style.barH

            K.Glyph {
                anchors.centerIn: parent
                scale: micPress.pressScale
                name: "mic_off"
                size: K.Style.barIcon
                tone: "alert"
                filled: true
            }

            K.Press {
                id: micPress
                radius: K.Style.radius
                onClicked: Toggles.toggleMic()
                onRightClicked: Toggles.toggleMic()
            }

            K.Hint {
                target: microphoneItem
                text: "Microphone muted, click to unmute"
                shown: micPress.hovered
            }
        }
    }
}
