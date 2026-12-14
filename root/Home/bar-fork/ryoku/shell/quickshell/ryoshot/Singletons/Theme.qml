pragma Singleton

import QtQuick
import Quickshell
import Ryoku.Ui.Singletons

Singleton {
    readonly property color accent: "#ffffff"
    readonly property color accentInk: "#000000"
    readonly property color panel: Qt.rgba(0, 0, 0, 0.92)
    readonly property color panelSolid: "#0a0a0a"
    readonly property color hair: "#2a2a2a"

    readonly property color ink: "#ffffff"
    readonly property color inkDim: "#c4c4c4"
    readonly property color inkFaint: "#7a7a7a"

    readonly property color scrim: Qt.rgba(0, 0, 0, 0.62)
    readonly property color danger: "#ff453a"

    readonly property color hover: Qt.rgba(1, 1, 1, 0.10)
    readonly property color press: Qt.rgba(1, 1, 1, 0.16)
    readonly property color field: Qt.rgba(1, 1, 1, 0.05)

    // An annotation ink must stay recognisable whatever the wallpaper palette is,
    // so the fixed marker inks are literals rather than palette-derived.
    readonly property var swatches: ["#ffd60a", "#ffffff", "#111111", "#e23b3b", "#f2c14e", "#5bbf73", "#4f8fe0", "#b06fe0"]

    // A redaction must not retint with the palette, or a screenshot shared later
    // would read differently from the one the user checked before sending.
    readonly property color redactSolid: "#121216"

    readonly property string ui: Tokens.ui
    readonly property string mono: Tokens.mono
    readonly property string jp: Tokens.jp

    readonly property int radius: Tokens.radius * 2
    readonly property int snap: Tokens.snap
    readonly property int move: Tokens.move
}
