import QtQuick
import Quickshell
import Quickshell.Wayland

// Shows one popup from the Python bar style on top of the Orpheus bar.
PanelWindow {
    id: host

    property string current: ""
    property string mode: ""
    readonly property int topGap: 52
    readonly property real uiScale: 0.8

    readonly property var layouts: ({
        "network": { file: "../../python/network/NetworkPopup.qml", w: 720, h: 600, side: "right" },
        "volume": { file: "../../python/volume/VolumePopup.qml", w: 410, h: 580, side: "right" },
        "calendar": { file: "../../python/calendar/CalendarPopup.qml", w: 429, h: 561, side: "center" },
        "weather": { file: "../../python/calendar/CalendarPopup.qml", w: 1111, h: 561, side: "center" },
        "music": { file: "../../python/media/MusicPopup.qml", w: 625, h: 260, side: "center" }
    })
    readonly property var layout: current !== "" ? layouts[current] : null

    function toggle(name, tab) {
        if (current === name && (tab === "" || tab === mode)) {
            current = "";
            return;
        }
        mode = tab;
        if (current === name)
            host.applyMode();
        else
            current = name;
    }

    onCurrentChanged: Qt.callLater(host.applyMode)

    function applyMode() {
        if (holder.item && holder.item.viewMode !== undefined)
            holder.item.viewMode = current;
        if (holder.item && mode !== "" && holder.item.gotoTab !== undefined)
            holder.item.gotoTab(mode);
    }

    visible: current !== ""
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "ryoku-python-popup"
    WlrLayershell.keyboardFocus: current !== "" ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    Shortcut {
        sequence: "Escape"
        context: Qt.WindowShortcut
        onActivated: host.current = ""
    }

    // click anywhere outside closes
    MouseArea {
        anchors.fill: parent
        onClicked: host.current = ""
    }

    Item {
        width: host.layout ? host.layout.w * host.uiScale : 0
        height: host.layout ? host.layout.h * host.uiScale : 0
        x: !host.layout ? 0 : host.layout.side === "right" ? host.width - width - 5 : Math.round((host.width - width) / 2)
        y: host.topGap

        // swallows clicks on the popup's empty areas
        MouseArea {
            anchors.fill: parent
        }

        Loader {
            id: holder
            width: host.layout ? host.layout.w : 0
            height: host.layout ? host.layout.h : 0
            scale: host.uiScale
            transformOrigin: Item.TopLeft
            active: host.current !== ""
            source: host.layout ? host.layout.file : ""
            onLoaded: {
                // the popups start their intro and scans when they become visible
                if (item.viewMode !== undefined)
                    item.viewMode = host.current;
                item.visible = false;
                item.visible = true;
                Qt.callLater(host.applyMode);
            }
            onStatusChanged: if (status === Loader.Error) console.warn("python popup failed to load:", source)
        }
    }
}
