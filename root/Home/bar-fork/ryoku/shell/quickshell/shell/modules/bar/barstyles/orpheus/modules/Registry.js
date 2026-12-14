.pragma library

var entries = [
    { id: "logo", file: "Logo.qml", label: "Logo", icon: "adjust", card: "", desc: "Open Orpheus settings", home: "left" },
    { id: "workspaces", file: "Workspaces.qml", label: "Workspaces", icon: "view_carousel", card: "", desc: "Browse and switch workspaces", home: "left" },
    { id: "voice", file: "../voice/Voice.qml", label: "Voice", icon: "graphic_eq", card: "", desc: "Show what needs attention", centerOnly: true },
    { id: "media", file: "Media.qml", label: "Media", icon: "music_note", card: "media", desc: "Control current media" },
    { id: "sysmon", file: "Sysmon.qml", label: "System", icon: "monitoring", card: "system", desc: "Watch system resources" },
    { id: "tray", file: "Tray.qml", label: "Tray", icon: "apps", card: "tray", desc: "Open background applications" },
    { id: "notifications", file: "Notifications.qml", label: "Notifications", icon: "notifications", card: "notifications", desc: "Read notifications" },
    { id: "controls", file: "Controls.qml", label: "Controls", icon: "tune", card: "controls", desc: "Open quick controls" },
    { id: "battery", file: "Battery.qml", label: "Battery", icon: "battery_full", card: "power", desc: "Show battery and power" },
    { id: "power", file: "Power.qml", label: "Power", icon: "power_settings_new", card: "session", desc: "Open session actions" }
]

var defaultLayout = {
    left: ["logo", "workspaces"],
    center: ["voice"],
    right: ["tray", "controls", "battery"]
}

function find(id) {
    for (var i = 0; i < entries.length; ++i) {
        if (entries[i].id === id)
            return entries[i]
    }
    return null
}
